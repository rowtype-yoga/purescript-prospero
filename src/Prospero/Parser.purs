module Prospero.Parser
  ( parseQuery
  , parseOperation
  , parseOperationWithDefer
  , ParsedOperation
  , DeferredFragment
  , module Prospero.Parser.AST
  , module Prospero.Parser.Monad
  , module Prospero.Parser.Token
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Map (Map)
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Newtype (un)
import Data.Tuple.Nested (type (/\), (/\))
import Prospero.Execution as Exec
import Prospero.InputValue as IV
import Prospero.Parser.AST (Argument, Definition(..), Directive, Document(..), FieldNode, Fragment, FragmentSpread, InlineFragment, ObjectField, Operation, OperationType(..), Selection(..), SelectionSet, TypeCondition, TypeRef(..), Value(..), VariableDef)
import Prospero.Parser.GraphQL (parseDocument)
import Prospero.Parser.Lexer as Lexer
import Prospero.Parser.Monad (ParseError, runParser)
import Prospero.Parser.Monad as Monad
import Prospero.Parser.Token (Name(..), SourcePos, SourceRange, SourceToken, Token(..), Trivia(..), Wrapped(..))

type ParsedOperation =
  { operationType :: OperationType
  , selections :: Array Exec.Selection
  }

type DeferredFragment =
  { label :: Maybe String
  , selections :: Array Exec.Selection
  }

type Env =
  { fragments :: Map String Fragment
  , variables :: Map String IV.InputValue
  }

-- | Parse a query with variable values, returning operation type and resolved selections.
parseOperation :: String -> Map String IV.InputValue -> Either String ParsedOperation
parseOperation input variables = do
  doc <- parseDoc input
  let env = { fragments: collectFragments doc, variables }
  case findOperation doc of
    Nothing -> Left "No operation found"
    Just op -> Right
      { operationType: operationType op
      , selections: resolveSelections env (unwrapSelections op.selectionSet)
      }

-- | Parse with @defer support, separating deferred fragments from immediate selections.
parseOperationWithDefer
  :: String
  -> Map String IV.InputValue
  -> Either String { operationType :: OperationType, selections :: Array Exec.Selection, deferred :: Array DeferredFragment }
parseOperationWithDefer input variables = do
  doc <- parseDoc input
  let env = { fragments: collectFragments doc, variables }
  case findOperation doc of
    Nothing -> Left "No operation found"
    Just op -> do
      let astSels = unwrapSelections op.selectionSet
      let { immediate, deferred: defs } = splitDeferred env astSels
      Right
        { operationType: operationType op
        , selections: immediate
        , deferred: defs
        }

splitDeferred :: Env -> Array Selection -> { immediate :: Array Exec.Selection, deferred :: Array DeferredFragment }
splitDeferred env sels = Array.foldl go { immediate: [], deferred: [] } sels
  where
  go acc = case _ of
    SelectionInlineFragment frag
      | hasDefer frag.directives -> do
          let label = getDeferLabel env frag.directives
          let resolved = resolveSelections env (unwrapSelections frag.selectionSet)
          acc { deferred = acc.deferred <> [ { label, selections: resolved } ] }
    sel -> acc { immediate = acc.immediate <> resolveSelection env sel }

hasDefer :: Array Directive -> Boolean
hasDefer = Array.any \d -> (un Name d.name).name == "defer"

getDeferLabel :: Env -> Array Directive -> Maybe String
getDeferLabel _ directives = do
  d <- Array.find (\d -> (un Name d.name).name == "defer") directives
  let args = directiveArgs d
  case Map.lookup "label" args of
    Just (ValueString _ s) -> Just s
    _ -> Nothing

-- | Convenience wrapper: no variables, assumes query operation.
parseQuery :: String -> Either String (Array Exec.Selection)
parseQuery input = do
  doc <- parseDoc input
  let env = { fragments: collectFragments doc, variables: Map.empty }
  case findOperation doc of
    Nothing -> Left "No operation found"
    Just op -> Right (resolveSelections env (unwrapSelections op.selectionSet))

-- Internals

parseDoc :: String -> Either String Document
parseDoc input = case Lexer.lex input of
  Left err -> Left (formatLexError err)
  Right tokens -> case runParser tokens parseDocument of
    Left err -> Left (formatParseError err)
    Right doc -> Right doc

collectFragments :: Document -> Map String Fragment
collectFragments (Document defs) = Map.fromFoldable (Array.mapMaybe toFragment defs)
  where
  toFragment = case _ of
    FragmentDefinition frag -> Just ((un Name frag.name).name /\ frag)
    _ -> Nothing

findOperation :: Document -> Maybe Operation
findOperation (Document defs) = Array.findMap toOperation defs
  where
  toOperation = case _ of
    OperationDefinition op -> Just op
    _ -> Nothing

operationType :: Operation -> OperationType
operationType op = case op.operationType of
  Nothing -> Query
  Just (_ /\ ty) -> ty

unwrapSelections :: SelectionSet -> Array Selection
unwrapSelections (Wrapped { value }) = value

-- Selection resolution: fragments, aliases, directives

resolveSelections :: Env -> Array Selection -> Array Exec.Selection
resolveSelections env = Array.concatMap (resolveSelection env)

resolveSelection :: Env -> Selection -> Array Exec.Selection
resolveSelection env = case _ of
  SelectionField f -> resolveField env f
  SelectionFragmentSpread spread -> resolveFragmentSpread env spread
  SelectionInlineFragment frag -> resolveInlineFragment env frag

resolveField :: Env -> FieldNode -> Array Exec.Selection
resolveField env f
  | not (shouldInclude env f.directives) = []
  | otherwise = [ toExecField ]
      where
      toExecField = do
        let fieldName = (un Name f.name).name
        let
          responseKey = case f.alias of
            Just (aliasName /\ _) -> (un Name aliasName).name
            Nothing -> fieldName
        let fi = { responseKey, fieldName }
        let
          subs = case f.selectionSet of
            Nothing -> []
            Just ss -> resolveSelections env (unwrapSelections ss)
        case f.arguments of
          Nothing -> Exec.Field fi subs
          Just (Wrapped { value: args }) -> do
            let argMap = Map.fromFoldable (map (toExecArg env) args)
            Exec.FieldWithArgs fi argMap subs

resolveFragmentSpread :: Env -> FragmentSpread -> Array Exec.Selection
resolveFragmentSpread env spread
  | not (shouldInclude env spread.directives) = []
  | otherwise = case Map.lookup (un Name spread.name).name env.fragments of
      Nothing -> []
      Just frag -> resolveSelections env (unwrapSelections frag.selectionSet)

resolveInlineFragment :: Env -> InlineFragment -> Array Exec.Selection
resolveInlineFragment env frag
  | not (shouldInclude env frag.directives) = []
  | otherwise = resolveSelections env (unwrapSelections frag.selectionSet)

-- Directive evaluation

shouldInclude :: Env -> Array Directive -> Boolean
shouldInclude env directives = Array.all evalDirective directives
  where
  evalDirective d = do
    let name = (un Name d.name).name
    let args = directiveArgs d
    case name of
      "skip" -> not (getBoolArg env "if" args)
      "include" -> getBoolArg env "if" args
      _ -> true

directiveArgs :: Directive -> Map String Value
directiveArgs d = case d.arguments of
  Nothing -> Map.empty
  Just (Wrapped { value: args }) ->
    Map.fromFoldable (map (\a -> (un Name a.name).name /\ a.value) args)

getBoolArg :: Env -> String -> Map String Value -> Boolean
getBoolArg env key args = case Map.lookup key args of
  Just (ValueBoolean _ b) -> b
  Just (ValueVariable _ varName) -> case Map.lookup (un Name varName).name env.variables of
    Just (IV.InputBoolean b) -> b
    _ -> false
  _ -> false

-- Value conversion

toExecArg :: Env -> Argument -> String /\ IV.InputValue
toExecArg env arg = (un Name arg.name).name /\ toInputValue env arg.value

toInputValue :: Env -> Value -> IV.InputValue
toInputValue env = case _ of
  ValueVariable _ varName -> case Map.lookup (un Name varName).name env.variables of
    Just v -> v
    Nothing -> IV.InputNull
  ValueInt _ i -> IV.InputInt i
  ValueFloat _ n -> IV.InputNumber n
  ValueString _ s -> IV.InputString s
  ValueBlockString _ s -> IV.InputString s
  ValueBoolean _ b -> IV.InputBoolean b
  ValueNull _ -> IV.InputNull
  ValueEnum name -> IV.InputEnum (un Name name).name
  ValueList (Wrapped { value }) -> IV.InputList (map (toInputValue env) value)
  ValueObject (Wrapped { value: fields }) ->
    IV.InputObject (Map.fromFoldable (map (objFieldToEntry env) fields))

objFieldToEntry :: Env -> ObjectField -> String /\ IV.InputValue
objFieldToEntry env f = (un Name f.name).name /\ toInputValue env f.value

-- Error formatting

formatLexError :: { position :: { line :: Int, column :: Int }, message :: String } -> String
formatLexError err = "Lex error at " <> show err.position.line <> ":" <> show err.position.column <> ": " <> err.message

formatParseError :: Monad.ParseError -> String
formatParseError err = "Parse error at " <> show err.position.line <> ":" <> show err.position.column <> ": " <> err.message
