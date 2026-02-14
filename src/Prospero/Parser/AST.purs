module Prospero.Parser.AST where

import Data.Maybe (Maybe)

data Document = Document (Array Definition)

data Definition
  = QueryDef (Maybe String) (Array Selection)
  | MutationDef (Maybe String) (Array Selection)
  | ShorthandDef (Array Selection)

data Selection = FieldSelection Field

type Field =
  { alias :: Maybe String
  , name :: String
  , arguments :: Array Argument
  , selections :: Array Selection
  }

type Argument = { name :: String, value :: GqlValue }

data GqlValue
  = GqlStringValue String
  | GqlIntValue Int
  | GqlFloatValue Number
  | GqlBooleanValue Boolean
  | GqlNullValue
  | GqlEnumValue String
  | GqlListValue (Array GqlValue)
  | GqlObjectValue (Array { name :: String, value :: GqlValue })
  | GqlVariableValue String
