module Prospero.Client
  ( Selection(..)
  , select
  , withArgs
  , class GqlSelectFields
  , gqlSelectFields
  , class GqlSelectField
  , gqlSelectField
  , class FindField
  , class ScalarResult
  , class WrapResult
  ) where

import Prelude

import Data.Maybe (Maybe)
import Data.Newtype (class Newtype)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Record (get) as Record
import Type.Proxy (Proxy(..))
import Yoga.JSON (class WriteForeign, writeJSON)
import Yoga.Om (Om)

-- | A GraphQL selection fragment. Carries the query string at runtime,
-- | tracks parent object type and decoded result type at compile time.
newtype Selection (parent :: Type) (result :: Type) = Selection String

-- | Build a selection set from a record of field selectors.
-- |
-- | Use `unit` for scalar fields, nested `select` for object fields.
-- |
-- | ```purescript
-- | select @Character { name: unit, age: unit }
-- | -- Selection Character { name :: String, age :: Int }
-- |
-- | select @Query { characters: select @Character { name: unit } }
-- | -- Selection Query { characters :: Array { name :: String } }
-- | ```
select
  :: forall @a inner innerRL sel selRL result
   . Newtype a (Record inner)
  => RowToList inner innerRL
  => RowToList sel selRL
  => GqlSelectFields innerRL sel selRL result
  => Record sel
  -> Selection a (Record result)
select rec = Selection ("{ " <> gqlSelectFields @innerRL @sel @selRL @result rec (Proxy :: _ selRL) <> " }")

-- | Attach arguments to a nested selection.
-- |
-- | ```purescript
-- | select @Query { character: withArgs { name: "Alice" } (select @Character { name: unit }) }
-- | ```
withArgs
  :: forall args parent result
   . WriteForeign (Record args)
  => Record args
  -> Selection parent result
  -> Selection parent result
withArgs args (Selection fields) = Selection (renderArgs args <> " " <> fields)

renderArgs :: forall args. WriteForeign (Record args) => Record args -> String
renderArgs = writeJSON >>> jsonToGraphQLArgs

foreign import jsonToGraphQLArgs :: String -> String

-- | Walk the selection RowList, rendering each field and accumulating the result row.
class GqlSelectFields (innerRL :: RL.RowList Type) (sel :: Row Type) (selRL :: RL.RowList Type) (result :: Row Type) | innerRL selRL -> result where
  gqlSelectFields :: Record sel -> Proxy selRL -> String

instance GqlSelectFields innerRL sel RL.Nil () where
  gqlSelectFields _ _ = ""

else instance
  ( IsSymbol name
  , Row.Cons name selType selRest sel
  , GqlSelectField innerRL name selType resultType
  , GqlSelectFields innerRL sel selTail resultRest
  , Row.Cons name resultType resultRest result
  , Row.Lacks name resultRest
  ) =>
  GqlSelectFields innerRL sel (RL.Cons name selType selTail) result where
  gqlSelectFields rec _ = do
    let val = Record.get (Proxy :: _ name) rec
    let fieldStr = gqlSelectField @innerRL @name @selType @resultType val
    let rest = gqlSelectFields @innerRL @sel @selTail @resultRest rec (Proxy :: _ selTail)
    case rest of
      "" -> fieldStr
      _ -> fieldStr <> " " <> rest

-- | Render a single selected field. Determines the result type from the
-- | schema field type and the selection value type.
class GqlSelectField (innerRL :: RL.RowList Type) (name :: Symbol) (selType :: Type) (resultType :: Type) | innerRL name selType -> resultType where
  gqlSelectField :: selType -> String

-- Scalar: selection value is Unit, emit the field name
instance
  ( IsSymbol name
  , FindField innerRL name fieldType
  , ScalarResult fieldType resultType
  ) =>
  GqlSelectField innerRL name Unit resultType where
  gqlSelectField _ = reflectSymbol (Proxy :: _ name)

-- Nested object: selection value is Selection child (Record r)
else instance
  ( IsSymbol name
  , FindField innerRL name fieldType
  , WrapResult fieldType (Record r) resultType
  ) =>
  GqlSelectField innerRL name (Selection child (Record r)) resultType where
  gqlSelectField (Selection subSel) = reflectSymbol (Proxy :: _ name) <> " " <> subSel

-- | Find a field's type by name in the schema's RowList.
class FindField (rl :: RL.RowList Type) (name :: Symbol) (fieldType :: Type) | rl name -> fieldType

instance FindField (RL.Cons name ty tail) name ty
else instance FindField tail name ty => FindField (RL.Cons other otherTy tail) name ty

-- | Unwrap Om/metadata wrappers to get the scalar result type.
class ScalarResult (fieldType :: Type) (resultType :: Type) | fieldType -> resultType

instance ScalarResult String String
else instance ScalarResult Int Int
else instance ScalarResult Number Number
else instance ScalarResult Boolean Boolean
else instance ScalarResult a r => ScalarResult (Maybe a) (Maybe r)
else instance ScalarResult a r => ScalarResult (Om ctx errs a) r
else instance ScalarResult a a

-- | Wrap the selection result to match the field's container (Array, Maybe, Om).
class WrapResult (fieldType :: Type) (selResult :: Type) (resultType :: Type) | fieldType selResult -> resultType

instance WrapResult a selResult resultType => WrapResult (Om ctx errs a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Array a) selResult (Array resultType)
else instance WrapResult a selResult resultType => WrapResult (Maybe a) selResult (Maybe resultType)
else instance WrapResult a selResult selResult
