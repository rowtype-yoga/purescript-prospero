module Prospero.Parser
  ( parseQuery
  , module Prospero.Parser.AST
  , module Prospero.Parser.Monad
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Map as Map
import Data.Tuple.Nested (type (/\), (/\))
import Prospero.Execution as Exec
import Prospero.InputValue as IV
import Prospero.Parser.AST (Argument, Definition(..), Document(..), Field, GqlValue(..), Selection(..))
import Prospero.Parser.GraphQL (parseDocument)
import Prospero.Parser.Monad (ParseError, runParser)

parseQuery :: String -> Either String (Array Exec.Selection)
parseQuery input = case runParser input parseDocument of
  Left err -> Left (formatError err)
  Right (Document defs) -> Right (Array.concatMap definitionSelections defs)
  where
  definitionSelections = case _ of
    QueryDef _ sels -> map toExecSelection sels
    MutationDef _ sels -> map toExecSelection sels
    ShorthandDef sels -> map toExecSelection sels

toExecSelection :: Selection -> Exec.Selection
toExecSelection (FieldSelection field) = do
  let subs = map toExecSelection field.selections
  if Array.null field.arguments then
    Exec.Field field.name subs
  else do
    let args = Map.fromFoldable (map toExecArg field.arguments)
    Exec.FieldWithArgs field.name args subs

toExecArg :: Argument -> String /\ IV.InputValue
toExecArg arg = arg.name /\ toInputValue arg.value

toInputValue :: GqlValue -> IV.InputValue
toInputValue = case _ of
  GqlStringValue s -> IV.InputString s
  GqlIntValue i -> IV.InputInt i
  GqlFloatValue n -> IV.InputNumber n
  GqlBooleanValue b -> IV.InputBoolean b
  GqlNullValue -> IV.InputNull
  GqlEnumValue s -> IV.InputEnum s
  GqlListValue vs -> IV.InputList (map toInputValue vs)
  GqlObjectValue fields -> IV.InputObject (Map.fromFoldable (map fieldToEntry fields))
  GqlVariableValue _ -> IV.InputNull
  where
  fieldToEntry field = field.name /\ toInputValue field.value

formatError :: ParseError -> String
formatError err = "Parse error at position " <> show err.position <> ": " <> err.message
