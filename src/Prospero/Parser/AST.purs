module Prospero.Parser.AST where

import Prelude

import Data.Maybe (Maybe)
import Data.Tuple.Nested (type (/\))
import Prospero.Parser.Token (Name, SourceToken, Wrapped)

data Document = Document (Array Definition)

data Definition
  = OperationDefinition Operation
  | FragmentDefinition Fragment

type Operation =
  { operationType :: Maybe (SourceToken /\ OperationType)
  , name :: Maybe Name
  , variableDefinitions :: Maybe (Wrapped (Array VariableDef))
  , directives :: Array Directive
  , selectionSet :: SelectionSet
  }

data OperationType = Query | Mutation | Subscription

derive instance Eq OperationType
derive instance Ord OperationType

instance Show OperationType where
  show Query = "Query"
  show Mutation = "Mutation"
  show Subscription = "Subscription"

type Fragment =
  { keyword :: SourceToken
  , name :: Name
  , typeCondition :: TypeCondition
  , directives :: Array Directive
  , selectionSet :: SelectionSet
  }

type TypeCondition =
  { on :: SourceToken
  , name :: Name
  }

type SelectionSet = Wrapped (Array Selection)

data Selection
  = SelectionField FieldNode
  | SelectionFragmentSpread FragmentSpread
  | SelectionInlineFragment InlineFragment

type FieldNode =
  { alias :: Maybe (Name /\ SourceToken)
  , name :: Name
  , arguments :: Maybe (Wrapped (Array Argument))
  , directives :: Array Directive
  , selectionSet :: Maybe SelectionSet
  }

type FragmentSpread =
  { spread :: SourceToken
  , name :: Name
  , directives :: Array Directive
  }

type InlineFragment =
  { spread :: SourceToken
  , typeCondition :: Maybe TypeCondition
  , directives :: Array Directive
  , selectionSet :: SelectionSet
  }

type Argument =
  { name :: Name
  , colon :: SourceToken
  , value :: Value
  }

data Value
  = ValueVariable SourceToken Name
  | ValueInt SourceToken Int
  | ValueFloat SourceToken Number
  | ValueString SourceToken String
  | ValueBlockString SourceToken String
  | ValueBoolean SourceToken Boolean
  | ValueNull SourceToken
  | ValueEnum Name
  | ValueList (Wrapped (Array Value))
  | ValueObject (Wrapped (Array ObjectField))

type ObjectField =
  { name :: Name
  , colon :: SourceToken
  , value :: Value
  }

type VariableDef =
  { dollar :: SourceToken
  , name :: Name
  , colon :: SourceToken
  , "type" :: TypeRef
  , defaultValue :: Maybe (SourceToken /\ Value)
  , directives :: Array Directive
  }

data TypeRef
  = TypeNamed Name
  | TypeList (Wrapped TypeRef)
  | TypeNonNull TypeRef SourceToken

type Directive =
  { at :: SourceToken
  , name :: Name
  , arguments :: Maybe (Wrapped (Array Argument))
  }
