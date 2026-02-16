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
import Prim.Symbol as Symbol
import Prim.TypeError (class Fail, Text, Beside, Quote)
import Type.Proxy (Proxy(..))
import Type.RowList (class ListToRow)
import Yoga.JSON (class WriteForeign, writeJSON)
import Yoga.Om (Om)

newtype Selection (parent :: Type) (result :: Type) = Selection String

-- | Build a type-safe GraphQL selection using GraphQL-like syntax.
-- |
-- | ```purescript
-- | select @Character @"name age"
-- | -- :: Selection Character { name :: String, age :: Int }
-- |
-- | select @Query @"characters { name age }"
-- | -- :: Selection Query { characters :: Array { name :: String, age :: Int } }
-- | ```
select
  :: forall @a @fields inner innerRL resultRL result
   . Newtype a (Record inner)
  => RowToList inner innerRL
  => ParseGql fields innerRL resultRL
  => ListToRow resultRL result
  => IsSymbol fields
  => Selection a (Record result)
select = Selection ("{ " <> renderGql (Proxy :: _ fields) <> " }")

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

-- | Render the selection string at runtime.
renderGql :: forall @sym. IsSymbol sym => Proxy sym -> String
renderGql _ = do
  let raw = reflectSymbol (Proxy :: _ sym)
  normalizeFieldList raw

normalizeFieldList :: String -> String
normalizeFieldList s = do
  let words = String.split (Pattern ",") s >>= String.split (Pattern " ")
  Array.filter (_ /= "") words # Array.intercalate " "

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Type-level GraphQL parser
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- | Parse a GraphQL selection string against a parent type's RowList.
-- | Produces a result RowList of selected fields with their types.
class ParseGql (sym :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) | sym innerRL -> resultRL

instance ParseGql "" innerRL RL.Nil
else instance
  ( SkipSpaces sym sym'
  , ParseGqlTrimmed sym' innerRL resultRL
  ) =>
  ParseGql sym innerRL resultRL

class ParseGqlTrimmed (sym :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) | sym innerRL -> resultRL

instance ParseGqlTrimmed "" innerRL RL.Nil
else instance
  ( Symbol.Cons h t sym
  , ParseGqlGo h t "" innerRL RL.Nil outRL
  ) =>
  ParseGqlTrimmed sym innerRL outRL

-- Main character-by-character parser
-- acc: accumulated field name
-- innerRL: parent type's RowList
-- accRL: accumulated result fields
class
  ParseGqlGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | head tail acc innerRL accRL -> outRL

-- Space: field name boundary
instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc innerRL accRL outRL
  ) =>
  ParseGqlGo " " tail acc innerRL accRL outRL

-- Comma: same as space (optional separator)
else instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc innerRL accRL outRL
  ) =>
  ParseGqlGo "," tail acc innerRL accRL outRL

-- Open brace: start nested selection
else instance
  ( SkipSpaces tail rest
  , FindField innerRL acc fieldType
  , UnwrapField fieldType childType
  , Newtype childType (Record childInner)
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseGqlGo "{" tail acc innerRL accRL outRL

-- Close brace: shouldn't appear at top level
else instance
  Fail (Text "Unexpected '}' — not inside a nested selection") =>
  ParseGqlGo "}" tail acc innerRL accRL outRL

-- End of string: emit final field
else instance
  ( Symbol.Append acc h acc'
  , FindField innerRL acc' fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlGo h "" acc innerRL accRL (RL.Cons acc' resultType accRL)

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlGo nextH nextT acc' innerRL accRL outRL
  ) =>
  ParseGqlGo h tail acc innerRL accRL outRL

-- After space/comma: decide what comes next
class
  ParseGqlAfterSpace (rest :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest acc innerRL accRL -> outRL

-- End of string with empty acc: done
instance ParseGqlAfterSpace "" "" innerRL accRL accRL

-- End of string with field name: emit it
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAfterSpace "" acc innerRL accRL (RL.Cons acc resultType accRL)

-- Non-empty rest: peek
else instance
  ( Symbol.Cons h t rest
  , ParseGqlAfterSpaceByHead h t acc innerRL accRL outRL
  ) =>
  ParseGqlAfterSpace rest acc innerRL accRL outRL

class
  ParseGqlAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | head tail acc innerRL accRL -> outRL

-- Open brace after field name: nested selection
instance
  ( SkipSpaces tail rest
  , FindField innerRL acc fieldType
  , UnwrapField fieldType childType
  , Newtype childType (Record childInner)
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseGqlAfterSpaceByHead "{" tail acc innerRL accRL outRL

-- Leading space with empty acc (extra whitespace): just continue
else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t "" innerRL accRL outRL
  ) =>
  ParseGqlAfterSpaceByHead h t "" innerRL accRL outRL

-- Next field: emit current scalar, continue
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h t rest
  , ParseGqlGo h t "" innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseGqlAfterSpaceByHead h t acc innerRL accRL outRL

-- | Parse inside braces. Returns the nested result RowList and remaining string after '}'.
class
  ParseGqlNested (sym :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (rest :: Symbol)
  | sym innerRL accRL -> outRL rest

-- End of string without closing brace: error
instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNested "" innerRL accRL outRL rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlNestedGo h t "" innerRL accRL outRL rest
  ) =>
  ParseGqlNested sym innerRL accRL outRL rest

class
  ParseGqlNestedGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (rest :: Symbol)
  | head tail acc innerRL accRL -> outRL rest

-- Close brace with empty acc: done
instance ParseGqlNestedGo "}" tail "" innerRL accRL accRL tail

-- Close brace with field: emit and done
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedGo "}" tail acc innerRL accRL (RL.Cons acc resultType accRL) tail

-- Space/comma inside braces
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedGo " " tail acc innerRL accRL outRL restOut

else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedGo "," tail acc innerRL accRL outRL restOut

-- Open brace: sub-nested selection
else instance
  ( SkipSpaces tail rest
  , FindField innerRL acc fieldType
  , UnwrapField fieldType childType
  , Newtype childType (Record childInner)
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 innerRL (RL.Cons acc resultType accRL) outRL restOut
  ) =>
  ParseGqlNestedGo "{" tail acc innerRL accRL outRL restOut

-- End of string: error (unclosed brace)
else instance
  ( Symbol.Append acc h acc'
  , Fail (Text "Unclosed '{' — expected '}'")
  ) =>
  ParseGqlNestedGo h "" acc innerRL accRL outRL rest

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlNestedGo nextH nextT acc' innerRL accRL outRL rest
  ) =>
  ParseGqlNestedGo h tail acc innerRL accRL outRL rest

-- After space inside braces
class
  ParseGqlNestedAfterSpace (rest :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | rest acc innerRL accRL -> outRL restOut

-- End with empty acc: error
instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterSpace "" "" innerRL accRL outRL restOut

-- End with field: error
else instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterSpace "" acc innerRL accRL outRL restOut

-- Peek at next char
else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedAfterSpaceByHead h t acc innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedAfterSpace rest acc innerRL accRL outRL restOut

class
  ParseGqlNestedAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | head tail acc innerRL accRL -> outRL restOut

-- Close brace with empty acc: done
instance ParseGqlNestedAfterSpaceByHead "}" tail "" innerRL accRL accRL tail

-- Close brace with field: emit and done
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedAfterSpaceByHead "}" tail acc innerRL accRL (RL.Cons acc resultType accRL) tail

-- Open brace: nested selection on accumulated field
else instance
  ( SkipSpaces tail rest
  , FindField innerRL acc fieldType
  , UnwrapField fieldType childType
  , Newtype childType (Record childInner)
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 innerRL (RL.Cons acc resultType accRL) outRL restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead "{" tail acc innerRL accRL outRL restOut

-- Empty acc (leading space): continue
else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead h t "" innerRL accRL outRL restOut

-- Next field: emit current, continue
else instance
  ( FindField innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" innerRL (RL.Cons acc resultType accRL) outRL restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead h t acc innerRL accRL outRL restOut

-- Continue after nested selection inside braces
class
  ParseGqlNestedContinue (rest :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | rest innerRL accRL -> outRL restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedContinue "" innerRL accRL outRL restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedContinue rest innerRL accRL outRL restOut

-- Continue after nested selection at top level
class
  ParseGqlContinue (rest :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest innerRL accRL -> outRL

instance ParseGqlContinue "" innerRL accRL accRL
else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t "" innerRL accRL outRL
  ) =>
  ParseGqlContinue rest innerRL accRL outRL

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Field type resolution
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- | Find a field's type by name in the schema's RowList.
class FindField (rl :: RL.RowList Type) (name :: Symbol) (fieldType :: Type) | rl name -> fieldType

instance
  Fail (Beside (Text "Field ") (Beside (Quote name) (Text " not found in type"))) =>
  FindField RL.Nil name fieldType
else instance FindField (RL.Cons name ty tail) name ty
else instance FindField tail name ty => FindField (RL.Cons other otherTy tail) name ty

-- | Unwrap Om/Array/Maybe to find the child newtype for nested selections.
class UnwrapField (fieldType :: Type) (childType :: Type) | fieldType -> childType

instance UnwrapField a child => UnwrapField (Om ctx errs a) child
else instance UnwrapField a child => UnwrapField (Array a) child
else instance UnwrapField a child => UnwrapField (Maybe a) child
else instance UnwrapField a a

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

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Symbol utilities
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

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
