module Prospero.Parser
  ( parseQuery
  , module Prospero.Parser.AST
  , module Prospero.Parser.Monad
  , module Prospero.Parser.Token
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Map as Map
import Data.Newtype (un)
import Data.Tuple.Nested (type (/\), (/\))
import Prospero.Execution as Exec
import Prospero.InputValue as IV
import Prospero.Parser.AST (Argument, Definition(..), Directive, Document(..), FieldNode, Fragment, FragmentSpread, InlineFragment, ObjectField, Operation, OperationType(..), Selection(..), SelectionSet, TypeCondition, TypeRef(..), Value(..), VariableDef)
import Prospero.Parser.GraphQL (parseDocument)
import Prospero.Parser.Lexer as Lexer
import Prospero.Parser.Monad (ParseError, runParser)
import Prospero.Parser.Token (Name(..), Separated(..), SourcePos, SourceRange, SourceToken, Token(..), Trivia(..), Wrapped(..))
import Prospero.Parser.Monad as Monad

parseQuery :: String -> Either String (Array Exec.Selection)
parseQuery input = case Lexer.lex input of
  Left err -> Left (formatLexError err)
  Right tokens -> case runParser tokens parseDocument of
    Left err -> Left (formatParseError err)
    Right (Document defs) -> Right (Array.concatMap definitionSelections defs)

definitionSelections :: Definition -> Array Exec.Selection
definitionSelections = case _ of
  OperationDefinition op -> map toExecSelection (unwrapSelections op.selectionSet)
  FragmentDefinition _ -> []

unwrapSelections :: SelectionSet -> Array Selection
unwrapSelections (Wrapped { value }) = value

toExecSelection :: Selection -> Exec.Selection
toExecSelection = case _ of
  SelectionField field -> do
    let name = (un Name field.name).name
    let
      subs = case field.selectionSet of
        Nothing -> []
        Just ss -> map toExecSelection (unwrapSelections ss)
    case field.arguments of
      Nothing -> Exec.Field name subs
      Just (Wrapped { value: Separated { head, tail } }) -> do
        let allArgs = Array.cons head (map (\(_ /\ a) -> a) tail)
        let args = Map.fromFoldable (map toExecArg allArgs)
        Exec.FieldWithArgs name args subs
  SelectionFragmentSpread _ -> Exec.Field "__fragmentSpread" []
  SelectionInlineFragment frag -> do
    let subs = map toExecSelection (unwrapSelections frag.selectionSet)
    case Array.head subs of
      Just s -> s
      Nothing -> Exec.Field "__inlineFragment" []

toExecArg :: Argument -> String /\ IV.InputValue
toExecArg arg = (un Name arg.name).name /\ toInputValue arg.value

toInputValue :: Value -> IV.InputValue
toInputValue = case _ of
  ValueVariable _ name -> IV.InputString ("$" <> (un Name name).name)
  ValueInt _ i -> IV.InputInt i
  ValueFloat _ n -> IV.InputNumber n
  ValueString _ s -> IV.InputString s
  ValueBlockString _ s -> IV.InputString s
  ValueBoolean _ b -> IV.InputBoolean b
  ValueNull _ -> IV.InputNull
  ValueEnum name -> IV.InputEnum (un Name name).name
  ValueList (Wrapped { value }) -> IV.InputList (map toInputValue value)
  ValueObject (Wrapped { value: Separated { head, tail } }) ->
    IV.InputObject (Map.fromFoldable (map objFieldToEntry (Array.cons head (map (\(_ /\ f) -> f) tail))))

objFieldToEntry :: ObjectField -> String /\ IV.InputValue
objFieldToEntry field = (un Name field.name).name /\ toInputValue field.value

formatLexError :: { position :: { line :: Int, column :: Int }, message :: String } -> String
formatLexError err = "Lex error at " <> show err.position.line <> ":" <> show err.position.column <> ": " <> err.message

formatParseError :: Monad.ParseError -> String
formatParseError err = "Parse error at " <> show err.position.line <> ":" <> show err.position.column <> ": " <> err.message
