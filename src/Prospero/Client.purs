module Prospero.Client where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe)
import Data.Newtype (class Newtype)
import Data.String.Common (split) as String
import Data.String.Pattern (Pattern(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Type.RowList (class ListToRow)
import Prim.Symbol as Symbol
import Prim.TypeError (class Fail, Text)
import Type.Proxy (Proxy(..))
import Yoga.JSON (class WriteForeign, writeJSON)
import Yoga.Om (Om)

newtype Selection (parent :: Type) (result :: Type) = Selection String

select
  :: forall @a @fields inner innerRL resultRL result
   . Newtype a (Record inner)
  => RowToList inner innerRL
  => ParseFields fields innerRL resultRL
  => ListToRow resultRL result
  => RenderFields fields
  => Selection a (Record result)
select = Selection ("{ " <> renderFields (Proxy :: _ fields) <> " }")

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

-- | Parse a comma-separated field list symbol into a result RowList.
-- | E.g. ParseFields "name, age" innerRL resultRL
class ParseFields (sym :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) | sym innerRL -> resultRL

instance ParseFields "" innerRL RL.Nil
else instance
  ( Symbol.Cons h t sym
  , ParseFieldsGo h t "" innerRL RL.Nil outRL
  ) =>
  ParseFields sym innerRL outRL

class
  ParseFieldsGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | head tail acc innerRL accRL -> outRL

-- Space: skip and continue
instance
  ( SkipSpaces tail rest
  , ParseFieldsContinueOrEnd rest acc innerRL accRL outRL
  ) =>
  ParseFieldsGo " " tail acc innerRL accRL outRL

-- Comma with empty acc: error
else instance
  Fail (Text "Unexpected comma (missing field name)") =>
  ParseFieldsGo "," tail "" innerRL accRL outRL

-- Comma: emit field, continue
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  , SkipSpaces tail rest
  , ParseFieldsContinueAfterComma rest innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseFieldsGo "," tail acc innerRL accRL outRL

-- End of string: emit final field
else instance
  ( Symbol.Append acc h acc'
  , FindField innerRL acc' fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseFieldsGo h "" acc innerRL accRL (RL.Cons acc' resultType accRL)

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseFieldsGo nextH nextT acc' innerRL accRL outRL
  ) =>
  ParseFieldsGo h tail acc innerRL accRL outRL

-- After space: if acc is empty just skip spaces, otherwise emit field
class
  ParseFieldsContinueOrEnd (rest :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest acc innerRL accRL -> outRL

-- Empty acc + end: done
instance ParseFieldsContinueOrEnd "" "" innerRL accRL accRL

-- Non-empty acc + end: emit final field
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseFieldsContinueOrEnd "" acc innerRL accRL (RL.Cons acc resultType accRL)

-- Non-empty rest: peek at next char
else instance
  ( Symbol.Cons h t rest
  , ParseFieldsContinueOrEndByHead h t acc innerRL accRL outRL
  ) =>
  ParseFieldsContinueOrEnd rest acc innerRL accRL outRL

class
  ParseFieldsContinueOrEndByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | head tail acc innerRL accRL -> outRL

-- Comma after space: emit field, continue
instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  , SkipSpaces tail rest
  , ParseFieldsContinueAfterComma rest innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseFieldsContinueOrEndByHead "," tail acc innerRL accRL outRL

-- Non-comma after space with empty acc: continue parsing (leading spaces)
else instance
  ( Symbol.Cons h t rest
  , ParseFieldsGo h t "" innerRL accRL outRL
  ) =>
  ParseFieldsContinueOrEndByHead h t "" innerRL accRL outRL

-- Non-comma after space with non-empty acc: emit field, continue parsing next field
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h' t' rest
  , ParseFieldsGo h' t' "" innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseFieldsContinueOrEndByHead h t acc innerRL accRL outRL

class
  ParseFieldsContinueAfterComma (rest :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest innerRL accRL -> outRL

instance Fail (Text "Trailing comma in field list") => ParseFieldsContinueAfterComma "" innerRL accRL outRL
else instance
  ( Symbol.Cons h t rest
  , ParseFieldsGo h t "" innerRL accRL outRL
  ) =>
  ParseFieldsContinueAfterComma rest innerRL accRL outRL

-- | Render the field list at runtime from the symbol.
class RenderFields (sym :: Symbol) where
  renderFields :: Proxy sym -> String

instance (IsSymbol sym) => RenderFields sym where
  renderFields _ = do
    let raw = reflectSymbol (Proxy :: _ sym)
    -- Normalize: split on comma/space, rejoin with spaces
    normalizeFieldList raw

normalizeFieldList :: String -> String
normalizeFieldList s = do
  let words = String.split (Pattern ",") s >>= String.split (Pattern " ")
  Array.filter (_ /= "") words # Array.intercalate " "

-- | Skip leading spaces in a Symbol.
class SkipSpaces :: Symbol -> Symbol -> Constraint
class SkipSpaces sym result | sym -> result

instance SkipSpaces "" ""
else instance
  ( Symbol.Cons head tail sym
  , SkipSpacesGo head tail result
  ) =>
  SkipSpaces sym result

class SkipSpacesGo :: Symbol -> Symbol -> Symbol -> Constraint
class SkipSpacesGo head tail result | head tail -> result

instance SkipSpaces tail result => SkipSpacesGo " " tail result
else instance Symbol.Cons head tail result => SkipSpacesGo head tail result

-- | Extract the first word from a Symbol (up to space, comma, or end).
class ExtractWord :: Symbol -> Symbol -> Symbol -> Constraint
class ExtractWord sym word rest | sym -> word rest

instance ExtractWord "" "" ""
else instance
  ( Symbol.Cons h t sym
  , ExtractWordGo h t "" word rest
  ) =>
  ExtractWord sym word rest

class ExtractWordGo :: Symbol -> Symbol -> Symbol -> Symbol -> Symbol -> Constraint
class ExtractWordGo head tail acc word rest | head tail acc -> word rest

instance SkipSpaces tail rest => ExtractWordGo " " tail acc acc rest
else instance Symbol.Cons "," tail rest => ExtractWordGo "," tail acc acc rest
else instance Symbol.Append acc h word => ExtractWordGo h "" acc word ""
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ExtractWordGo nextH nextT acc' word rest
  ) =>
  ExtractWordGo h tail acc word rest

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
