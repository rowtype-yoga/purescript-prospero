module Prospero.Client where

import Prelude

import Data.Array as Array
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Array.NonEmpty as NonEmptyArray
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.String.Common (split) as String
import Data.String.Pattern (Pattern(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Control.Monad.Error.Class (throwError)
import Effect.Aff (Aff)
import Effect.Exception (error)
import Fetch (Method(..), fetch)
import Prospero.GqlQuery (GqlQuery, GqlMutation)
import Prospero.Metadata (class IsGql)
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Prim.Symbol as Symbol
import Prim.TypeError (class Fail, Text, Beside, Quote, Above)
import Type.Proxy (Proxy(..))
import Type.RowList (class ListToRow)
import Yoga.JSON (class ReadForeign, class WriteForeign, writeJSON, read)
import Yoga.Om (Om)

type ClientError = { message :: String }

data QueryResult r
  = Success (Record r)
  | PartialSuccess (Record r) (NonEmptyArray ClientError)
  | Failure (NonEmptyArray ClientError)

newtype Selection (parent :: Type) (result :: Type) = Selection String

select
  :: forall @a @fields kind name inner innerRL resultRL result
   . Newtype a (Record inner)
  => IsGql kind name a
  => RowToList inner innerRL
  => ParseGql fields name innerRL resultRL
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

foreign import substituteParams :: String -> forall r. Record r -> String

class RecordRow (rec :: Type) (row :: Row Type) | rec -> row

instance RecordRow (Record row) row

selection
  :: forall @q @fields qRow qRL resultRL result
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Query" qRL resultRL
  => ListToRow resultRL result
  => IsSymbol fields
  => Selection q (Record result)
selection = Selection ("{ " <> renderGql (Proxy :: _ fields) <> " }")

runSelection
  :: forall @a result params
   . ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => String
  -> Record params
  -> Selection a (Record result)
  -> Aff (QueryResult result)
runSelection = runSelectionWith "query"

runMutationSelection
  :: forall @a result params
   . ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => String
  -> Record params
  -> Selection a (Record result)
  -> Aff (QueryResult result)
runMutationSelection = runSelectionWith "mutation"

runSelectionWith
  :: forall @a result params
   . ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => String
  -> String
  -> Record params
  -> Selection a (Record result)
  -> Aff (QueryResult result)
runSelectionWith prefix url params (Selection q) = do
  let body = writeJSON { query: prefix <> " " <> substituteParams q params }
  { json } <- fetch url { method: POST, body, headers: { "Content-Type": "application/json" } }
  foreign_ <- json
  case read foreign_ of
    Left errs -> throwError (error (show errs))
    Right (r :: { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }) ->
      pure case r."data", r.errors >>= NonEmptyArray.fromArray of
        Just d, Nothing -> Success d
        Just d, Just errs -> PartialSuccess d errs
        Nothing, Just errs -> Failure errs
        Nothing, Nothing -> Failure (NonEmptyArray.singleton { message: "No data returned" })

runQuery
  :: forall @q @fields qRow qRL resultRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Query" qRL resultRL
  => ListToRow resultRL result
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => IsSymbol fields
  => String
  -> Record params
  -> Aff (QueryResult result)
runQuery url params = runSelection url params (selection @q @fields)

mutationSelection
  :: forall @q @fields qRow qRL resultRL result
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Mutation" qRL resultRL
  => ListToRow resultRL result
  => IsSymbol fields
  => Selection q (Record result)
mutationSelection = Selection ("{ " <> renderGql (Proxy :: _ fields) <> " }")

runMutation
  :: forall @q @fields qRow qRL resultRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Mutation" qRL resultRL
  => ListToRow resultRL result
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => IsSymbol fields
  => String
  -> Record params
  -> Aff (QueryResult result)
runMutation url params = runMutationSelection url params (mutationSelection @q @fields)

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

class ParseGql (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) | sym innerRL -> resultRL

instance ParseGql "" parentName innerRL RL.Nil
else instance
  ( SkipSpaces sym sym'
  , ParseGqlTrimmed sym' parentName innerRL resultRL
  ) =>
  ParseGql sym parentName innerRL resultRL

class ParseGqlTrimmed (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) | sym innerRL -> resultRL

instance ParseGqlTrimmed "" parentName innerRL RL.Nil
else instance
  ( Symbol.Cons h t sym
  , ParseGqlGo h t "" parentName innerRL RL.Nil outRL
  ) =>
  ParseGqlTrimmed sym parentName innerRL outRL

class
  ParseGqlGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | head tail acc innerRL accRL -> outRL

-- Space
instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL outRL
  ) =>
  ParseGqlGo " " tail acc parentName innerRL accRL outRL

-- Comma
else instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL outRL
  ) =>
  ParseGqlGo "," tail acc parentName innerRL accRL outRL

-- Open paren: skip args, continue with same acc
else instance
  ( SkipParens tail rest
  , ParseGqlAfterArgs rest acc parentName innerRL accRL outRL
  ) =>
  ParseGqlGo "(" tail acc parentName innerRL accRL outRL

-- Open brace: nested selection
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ChildRecord childType childName childInner
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childName childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseGqlGo "{" tail acc parentName innerRL accRL outRL

-- Close brace at top level
else instance
  Fail (Text "Unexpected '}' — not inside a nested selection") =>
  ParseGqlGo "}" tail acc parentName innerRL accRL outRL

-- End of string: emit final field
else instance
  ( Symbol.Append acc h acc'
  , FindField parentName innerRL acc' fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlGo h "" acc parentName innerRL accRL (RL.Cons acc' resultType accRL)

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlGo nextH nextT acc' parentName innerRL accRL outRL
  ) =>
  ParseGqlGo h tail acc parentName innerRL accRL outRL

-- After space/comma
class
  ParseGqlAfterSpace (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest acc innerRL accRL -> outRL

instance ParseGqlAfterSpace "" "" parentName innerRL accRL accRL

else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAfterSpace "" acc parentName innerRL accRL (RL.Cons acc resultType accRL)

else instance
  ( Symbol.Cons h t rest
  , ParseGqlAfterSpaceByHead h t acc parentName innerRL accRL outRL
  ) =>
  ParseGqlAfterSpace rest acc parentName innerRL accRL outRL

class
  ParseGqlAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | head tail acc innerRL accRL -> outRL

-- Open brace: nested
instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ChildRecord childType childName childInner
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childName childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseGqlAfterSpaceByHead "{" tail acc parentName innerRL accRL outRL

-- Empty acc (whitespace): continue
else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t "" parentName innerRL accRL outRL
  ) =>
  ParseGqlAfterSpaceByHead h t "" parentName innerRL accRL outRL

-- Next field: emit current, continue
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h t rest
  , ParseGqlGo h t "" parentName innerRL (RL.Cons acc resultType accRL) outRL
  ) =>
  ParseGqlAfterSpaceByHead h t acc parentName innerRL accRL outRL

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Nested parser (inside braces)
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class
  ParseGqlNested (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (rest :: Symbol)
  | sym innerRL accRL -> outRL rest

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNested "" parentName innerRL accRL outRL rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlNestedGo h t "" parentName innerRL accRL outRL rest
  ) =>
  ParseGqlNested sym parentName innerRL accRL outRL rest

class
  ParseGqlNestedGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (rest :: Symbol)
  | head tail acc innerRL accRL -> outRL rest

-- Close brace empty acc
instance ParseGqlNestedGo "}" tail "" parentName innerRL accRL accRL tail

-- Close brace with field
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedGo "}" tail acc parentName innerRL accRL (RL.Cons acc resultType accRL) tail

-- Space/comma
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedGo " " tail acc parentName innerRL accRL outRL restOut

else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedGo "," tail acc parentName innerRL accRL outRL restOut

-- Open paren inside braces: skip args, continue with same acc
else instance
  ( SkipParens tail rest
  , ParseGqlNestedAfterArgs rest acc parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedGo "(" tail acc parentName innerRL accRL outRL restOut

-- Open brace: sub-nested
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ChildRecord childType childName childInner
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childName childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) outRL restOut
  ) =>
  ParseGqlNestedGo "{" tail acc parentName innerRL accRL outRL restOut

-- End of string: unclosed
else instance
  ( Symbol.Append acc h acc'
  , Fail (Text "Unclosed '{' — expected '}'")
  ) =>
  ParseGqlNestedGo h "" acc parentName innerRL accRL outRL rest

-- Regular char
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlNestedGo nextH nextT acc' parentName innerRL accRL outRL rest
  ) =>
  ParseGqlNestedGo h tail acc parentName innerRL accRL outRL rest

-- After space inside braces
class
  ParseGqlNestedAfterSpace (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | rest acc innerRL accRL -> outRL restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterSpace "" "" parentName innerRL accRL outRL restOut

else instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterSpace "" acc parentName innerRL accRL outRL restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedAfterSpaceByHead h t acc parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedAfterSpace rest acc parentName innerRL accRL outRL restOut

class
  ParseGqlNestedAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | head tail acc innerRL accRL -> outRL restOut

-- Close brace empty acc
instance ParseGqlNestedAfterSpaceByHead "}" tail "" parentName innerRL accRL accRL tail

-- Close brace with field
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedAfterSpaceByHead "}" tail acc parentName innerRL accRL (RL.Cons acc resultType accRL) tail

-- Open brace: nested
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ChildRecord childType childName childInner
  , RowToList childInner childInnerRL
  , ParseGqlNested rest childName childInnerRL RL.Nil nestedRL afterBrace
  , ListToRow nestedRL nestedRow
  , WrapResult fieldType (Record nestedRow) resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) outRL restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead "{" tail acc parentName innerRL accRL outRL restOut

-- Empty acc: continue
else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead h t "" parentName innerRL accRL outRL restOut

-- Next field: emit current, continue
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" parentName innerRL (RL.Cons acc resultType accRL) outRL restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead h t acc parentName innerRL accRL outRL restOut

-- After args inside braces: what comes after field(args) inside { }
class
  ParseGqlNestedAfterArgs (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | rest acc innerRL accRL -> outRL restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterArgs "" acc parentName innerRL accRL outRL restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t acc parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedAfterArgs rest acc parentName innerRL accRL outRL restOut

-- Continue after nested inside braces
class
  ParseGqlNestedContinue (rest :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type) (restOut :: Symbol)
  | rest innerRL accRL -> outRL restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedContinue "" parentName innerRL accRL outRL restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" parentName innerRL accRL outRL restOut
  ) =>
  ParseGqlNestedContinue rest parentName innerRL accRL outRL restOut

-- Continue after nested at top level
class
  ParseGqlContinue (rest :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest innerRL accRL -> outRL

instance ParseGqlContinue "" parentName innerRL accRL accRL
else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t "" parentName innerRL accRL outRL
  ) =>
  ParseGqlContinue rest parentName innerRL accRL outRL

-- After args: what comes after field(args) — could be { or space or end
class
  ParseGqlAfterArgs (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (outRL :: RL.RowList Type)
  | rest acc innerRL accRL -> outRL

-- End of string: scalar field
instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAfterArgs "" acc parentName innerRL accRL (RL.Cons acc resultType accRL)

else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t acc parentName innerRL accRL outRL
  ) =>
  ParseGqlAfterArgs rest acc parentName innerRL accRL outRL

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Field type resolution
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class FindField (parentName :: Symbol) (rl :: RL.RowList Type) (name :: Symbol) (fieldType :: Type) | rl name -> fieldType

instance
  Fail
    ( Above
        (Beside (Text "Field ") (Beside (Quote name) (Beside (Text " does not exist on type ") (Quote parentName))))
        (Text "")
    ) =>
  FindField parentName RL.Nil name fieldType
else instance FindField parentName (RL.Cons name ty tail) name ty
else instance FindField parentName tail name ty => FindField parentName (RL.Cons other otherTy tail) name ty

class UnwrapField (fieldType :: Type) (childType :: Type) | fieldType -> childType

instance UnwrapField a child => UnwrapField (GqlQuery args a) child
else instance UnwrapField a child => UnwrapField (GqlMutation args a) child
else instance UnwrapField a child => UnwrapField (Om ctx errs a) child
else instance UnwrapField a child => UnwrapField (Array a) child
else instance UnwrapField a child => UnwrapField (Maybe a) child
else instance UnwrapField a child => UnwrapField (Record args -> a) child
else instance UnwrapField a a

class ChildRecord (childType :: Type) (childName :: Symbol) (childInner :: Row Type) | childType -> childName childInner

instance ChildRecord (Record inner) "Object" inner
else instance (Newtype a (Record inner), IsGql kind name a) => ChildRecord a name inner

class ScalarResult (fieldType :: Type) (resultType :: Type) | fieldType -> resultType

instance ScalarResult String String
else instance ScalarResult Int Int
else instance ScalarResult Number Number
else instance ScalarResult Boolean Boolean
else instance ScalarResult a r => ScalarResult (Maybe a) (Maybe r)
else instance ScalarResult a r => ScalarResult (GqlQuery args a) r
else instance ScalarResult a r => ScalarResult (GqlMutation args a) r
else instance ScalarResult a r => ScalarResult (Om ctx errs a) r
else instance ScalarResult a r => ScalarResult (Record args -> a) r
else instance ScalarResult a a

class WrapResult (fieldType :: Type) (selResult :: Type) (resultType :: Type) | fieldType selResult -> resultType

instance WrapResult a selResult resultType => WrapResult (GqlQuery args a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (GqlMutation args a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Om ctx errs a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Record args -> a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Array a) selResult (Array resultType)
else instance WrapResult a selResult resultType => WrapResult (Maybe a) selResult (Maybe resultType)
else instance WrapResult a selResult selResult

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Argument extraction from schema field types
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class ExtractArgs (fieldType :: Type) (args :: Row Type) | fieldType -> args

instance ExtractArgs (GqlQuery (Record args) a) args
else instance ExtractArgs (GqlMutation (Record args) a) args
else instance ExtractArgs (GqlQuery Unit a) ()
else instance ExtractArgs (GqlMutation Unit a) ()
else instance ExtractArgs a ()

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

-- Skip balanced parentheses: SkipParens "x, y) rest" => "rest"
-- Input starts AFTER the opening "("
class SkipParens :: Symbol -> Symbol -> Constraint
class SkipParens sym rest | sym -> rest

instance
  Fail (Text "Unclosed '(' — expected ')'") =>
  SkipParens "" rest

else instance
  ( Symbol.Cons h t sym
  , SkipParensGo h t rest
  ) =>
  SkipParens sym rest

class SkipParensGo :: Symbol -> Symbol -> Symbol -> Constraint
class SkipParensGo head tail rest | head tail -> rest

instance SkipParensGo ")" tail tail
else instance (SkipParens tail afterInner, SkipParens afterInner rest) => SkipParensGo "(" tail rest
else instance SkipParens tail rest => SkipParensGo h tail rest
