module Prospero.Client (module Prospero.Client.GqlUnion, module Prospero.Client) where

import Prelude

import Data.Array as Array
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Array.NonEmpty as NonEmptyArray
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.Variant (Variant)
import Data.String.Common (split) as String
import Data.String.Pattern (Pattern(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Control.Monad.Error.Class (throwError)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Aff.AVar as AVar
import Effect.Class (liftEffect)
import Effect.Exception (error)
import Fetch (Method(..), fetch)
import Foreign (Foreign)
import Prospero.Client.WebSocket as CWS
import Prospero.GqlQuery (Query, Mutation, Subscription)
import Prospero.Metadata (class IsGql, Union, GqlObject_, GqlEnum_, GqlUnion_, Described, Cost, MaxAge, Private)
import Prospero.Metadata as Gql
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Prim.Symbol as Symbol
import Prim.TypeError (class Fail, Text, Beside, Quote, Above)
import Type.Proxy (Proxy(..))
import Type.RowList (class ListToRow)
import Yoga.JSON (class ReadForeign, class WriteForeign, writeJSON, readJSON_, read)
import Yoga.Om (Om)
import Prospero.Client.GqlUnion (GqlUnion(..))

type ClientError = { message :: String }

data QueryResult r
  = Success (Record r)
  | PartialSuccess (Record r) (NonEmptyArray ClientError)
  | Failure (NonEmptyArray ClientError)

recoverPartialSuccess :: forall r. QueryResult r -> Maybe { result :: Record r, errors :: Array ClientError }
recoverPartialSuccess (Success d) = Just { result: d, errors: [] }
recoverPartialSuccess (PartialSuccess d errs) = Just { result: d, errors: NonEmptyArray.toArray errs }
recoverPartialSuccess (Failure _) = Nothing

newtype Selection (parent :: Type) (result :: Type) (params :: Row Type) = Selection String

withArgs
  :: forall args parent result params
   . WriteForeign (Record args)
  => Record args
  -> Selection parent result params
  -> Selection parent result params
withArgs args (Selection fields) = Selection (renderArgs args <> " " <> fields)

renderArgs :: forall args. WriteForeign (Record args) => Record args -> String
renderArgs = writeJSON >>> jsonToGraphQLArgs

foreign import jsonToGraphQLArgs :: String -> String

foreign import substituteParamsImpl :: String -> String -> String

substituteParams :: forall r. WriteForeign (Record r) => String -> Record r -> String
substituteParams query params = substituteParamsImpl query (writeJSON params)

foreign import injectTypename :: String -> String

class RecordRow (rec :: Type) (row :: Row Type) | rec -> row

instance RecordRow (Record row) row

selection
  :: forall @q @fields qRow qRL resultRL paramsRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Query" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL params
  => IsSymbol fields
  => Selection q (Record result) params
selection = Selection ("{ " <> renderGql (Proxy :: _ fields) <> " }")

runSelection
  :: forall @a result params
   . ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => WriteForeign (Record params)
  => String
  -> Record params
  -> Selection a (Record result) params
  -> Aff (QueryResult result)
runSelection = runSelectionWith "query"

runMutationSelection
  :: forall @a result params
   . ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => WriteForeign (Record params)
  => String
  -> Record params
  -> Selection a (Record result) params
  -> Aff (QueryResult result)
runMutationSelection = runSelectionWith "mutation"

runSelectionWith
  :: forall @a result params
   . ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => WriteForeign (Record params)
  => String
  -> String
  -> Record params
  -> Selection a (Record result) params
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
  :: forall @q @fields qRow qRL resultRL paramsRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Query" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL params
  => WriteForeign (Record params)
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => IsSymbol fields
  => String
  -> Record params
  -> Aff (QueryResult result)
runQuery url params = runSelection url params (selection @q @fields)

mutationSelection
  :: forall @q @fields qRow qRL resultRL paramsRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Mutation" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL params
  => IsSymbol fields
  => Selection q (Record result) params
mutationSelection = Selection ("{ " <> renderGql (Proxy :: _ fields) <> " }")

runMutation
  :: forall @q @fields qRow qRL resultRL paramsRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Mutation" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL params
  => WriteForeign (Record params)
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array ClientError) }
  => IsSymbol fields
  => String
  -> Record params
  -> Aff (QueryResult result)
runMutation url params = runMutationSelection url params (mutationSelection @q @fields)

subscriptionSelection
  :: forall @q @fields qRow qRL resultRL paramsRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Subscription" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL params
  => IsSymbol fields
  => Selection q (Record result) params
subscriptionSelection = Selection ("{ " <> renderGql (Proxy :: _ fields) <> " }")

subscribe
  :: forall @q @fields qRow qRL resultRL paramsRL result params
   . RecordRow q qRow
  => RowToList qRow qRL
  => ParseGql fields "Subscription" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL params
  => WriteForeign (Record params)
  => ReadForeign (Record result)
  => IsSymbol fields
  => String
  -> Record params
  -> (QueryResult result -> Effect Unit)
  -> Aff (Effect Unit)
subscribe url params callback = do
  let Selection q = subscriptionSelection @q @fields
  let query = "subscription " <> substituteParams q params
  ackVar <- AVar.empty
  let
    onOpen ws' = CWS.send ws' (writeJSON { "type": "connection_init" })
    onMessage msg = case parseServerMessage msg of
      Just ConnectionAck ->
        launchAff_ (void $ AVar.tryPut unit ackVar)
      Just (Next payload) ->
        case read payload of
          Right (d :: Record result) -> callback (Success d)
          Left _ -> pure unit
      Just (ServerError errMsg) ->
        callback (Failure (NonEmptyArray.singleton { message: errMsg }))
      _ -> pure unit
  ws <- CWS.connect url onOpen onMessage (pure unit) (\_ -> pure unit) # liftEffect
  AVar.take ackVar
  CWS.send ws (writeJSON { "type": "subscribe", id: "1", payload: { query } }) # liftEffect
  pure do
    CWS.send ws (writeJSON { "type": "complete", id: "1" })
    CWS.close ws

data ServerMessage
  = ConnectionAck
  | Next Foreign
  | ServerError String
  | ServerComplete

parseServerMessage :: String -> Maybe ServerMessage
parseServerMessage str = do
  r :: { "type" :: String } <- readJSON_ str
  case r."type" of
    "connection_ack" -> Just ConnectionAck
    "next" -> do
      r' :: { payload :: Foreign } <- readJSON_ str
      Just (Next r'.payload)
    "error" -> do
      r' :: { payload :: Array { message :: String } } <- readJSON_ str
      case Array.head r'.payload of
        Just { message } -> Just (ServerError message)
        Nothing -> Just (ServerError "Unknown error")
    "complete" -> Just ServerComplete
    _ -> Nothing

renderGql :: forall @sym. IsSymbol sym => Proxy sym -> String
renderGql _ = do
  let raw = reflectSymbol (Proxy :: _ sym)
  injectTypename (normalizeFieldList raw)

normalizeFieldList :: String -> String
normalizeFieldList s = do
  let words = String.split (Pattern ",") s >>= String.split (Pattern " ")
  Array.filter (_ /= "") words # Array.intercalate " "

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Type-level GraphQL parser
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class ParseGql (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) (paramsRL :: RL.RowList Type) | sym innerRL -> resultRL paramsRL

instance ParseGql "" parentName innerRL RL.Nil RL.Nil
else instance
  ( SkipSpaces sym sym'
  , ParseGqlTrimmed sym' parentName innerRL resultRL paramsRL
  ) =>
  ParseGql sym parentName innerRL resultRL paramsRL

class ParseGqlTrimmed (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (resultRL :: RL.RowList Type) (paramsRL :: RL.RowList Type) | sym innerRL -> resultRL paramsRL

instance ParseGqlTrimmed "" parentName innerRL RL.Nil RL.Nil
else instance
  ( Symbol.Cons h t sym
  , ParseGqlGo h t "" parentName innerRL RL.Nil RL.Nil outRL paramsRL
  ) =>
  ParseGqlTrimmed sym parentName innerRL outRL paramsRL

class
  ParseGqlGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | head tail acc innerRL accRL paramsIn -> outRL paramsOut

-- Whitespace
instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo " " tail acc parentName innerRL accRL paramsIn outRL paramsOut

else instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo "\n" tail acc parentName innerRL accRL paramsIn outRL paramsOut

else instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo "\t" tail acc parentName innerRL accRL paramsIn outRL paramsOut

else instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo "\r" tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- Comma
else instance
  ( SkipSpaces tail rest
  , ParseGqlAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo "," tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- Open paren: parse args, extract $params
else instance
  ( FindField parentName innerRL acc fieldType
  , ExtractArgs fieldType argsRow
  , RowToList argsRow argsRL
  , ParseGqlArgs tail argsRL paramsIn paramsAfterArgs rest
  , ParseGqlAfterArgs rest acc parentName innerRL accRL paramsAfterArgs outRL paramsOut
  ) =>
  ParseGqlGo "(" tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- Open brace: nested selection (object or union)
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) paramsAfterNested outRL paramsOut
  ) =>
  ParseGqlGo "{" tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- Close brace at top level
else instance
  Fail (Text "Unexpected '}' — not inside a nested selection") =>
  ParseGqlGo "}" tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- Colon: alias — acc is the alias, field name follows
else instance
  ( AssertNonEmpty acc
  , SkipSpaces tail rest
  , Symbol.Cons h2 t2 rest
  , ParseGqlAliasedFieldGo h2 t2 "" acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo ":" tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- End of string: emit final field
else instance
  ( Symbol.Append acc h acc'
  , FindField parentName innerRL acc' fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlGo h "" acc parentName innerRL accRL paramsIn (RL.Cons acc' resultType accRL) paramsIn

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlGo nextH nextT acc' parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlGo h tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- After space/comma
class
  ParseGqlAfterSpace (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | rest acc innerRL accRL paramsIn -> outRL paramsOut

instance ParseGqlAfterSpace "" "" parentName innerRL accRL paramsIn accRL paramsIn

else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAfterSpace "" acc parentName innerRL accRL paramsIn (RL.Cons acc resultType accRL) paramsIn

else instance
  ( Symbol.Cons h t rest
  , ParseGqlAfterSpaceByHead h t acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut

class
  ParseGqlAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | head tail acc innerRL accRL paramsIn -> outRL paramsOut

-- Open brace: nested (object or union)
instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) paramsAfterNested outRL paramsOut
  ) =>
  ParseGqlAfterSpaceByHead "{" tail acc parentName innerRL accRL paramsIn outRL paramsOut

-- Empty acc (whitespace): continue
else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t "" parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAfterSpaceByHead h t "" parentName innerRL accRL paramsIn outRL paramsOut

-- Next field: emit current, continue
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h t rest
  , ParseGqlGo h t "" parentName innerRL (RL.Cons acc resultType accRL) paramsIn outRL paramsOut
  ) =>
  ParseGqlAfterSpaceByHead h t acc parentName innerRL accRL paramsIn outRL paramsOut

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Nested parser (inside braces)
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class
  ParseGqlNested (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol)
  | sym innerRL accRL paramsIn -> outRL paramsOut rest

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNested "" parentName innerRL accRL paramsIn outRL paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlNestedGo h t "" parentName innerRL accRL paramsIn outRL paramsOut rest
  ) =>
  ParseGqlNested sym parentName innerRL accRL paramsIn outRL paramsOut rest

class
  ParseGqlNestedGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol)
  | head tail acc innerRL accRL paramsIn -> outRL paramsOut rest

-- Close brace empty acc
instance ParseGqlNestedGo "}" tail "" parentName innerRL accRL paramsIn accRL paramsIn tail

-- Close brace with field
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedGo "}" tail acc parentName innerRL accRL paramsIn (RL.Cons acc resultType accRL) paramsIn tail

-- Whitespace / comma
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo " " tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo "\n" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo "\t" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo "\r" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut

else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo "," tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Open paren inside braces: parse args, extract $params
else instance
  ( FindField parentName innerRL acc fieldType
  , ExtractArgs fieldType argsRow
  , RowToList argsRow argsRL
  , ParseGqlArgs tail argsRL paramsIn paramsAfterArgs rest
  , ParseGqlNestedAfterArgs rest acc parentName innerRL accRL paramsAfterArgs outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo "(" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Open brace: sub-nested (object or union)
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) paramsAfterNested outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo "{" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Colon: alias — acc is the alias, field name follows
else instance
  ( AssertNonEmpty acc
  , SkipSpaces tail rest
  , Symbol.Cons h2 t2 rest
  , ParseGqlNestedAliasedFieldGo h2 t2 "" acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedGo ":" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- End of string: unclosed
else instance
  ( Symbol.Append acc h acc'
  , Fail (Text "Unclosed '{' — expected '}'")
  ) =>
  ParseGqlNestedGo h "" acc parentName innerRL accRL paramsIn outRL paramsOut rest

-- Regular char
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlNestedGo nextH nextT acc' parentName innerRL accRL paramsIn outRL paramsOut rest
  ) =>
  ParseGqlNestedGo h tail acc parentName innerRL accRL paramsIn outRL paramsOut rest

-- After space inside braces
class
  ParseGqlNestedAfterSpace (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | rest acc innerRL accRL paramsIn -> outRL paramsOut restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterSpace "" "" parentName innerRL accRL paramsIn outRL paramsOut restOut

else instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterSpace "" acc parentName innerRL accRL paramsIn outRL paramsOut restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedAfterSpaceByHead h t acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAfterSpace rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut

class
  ParseGqlNestedAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | head tail acc innerRL accRL paramsIn -> outRL paramsOut restOut

-- Close brace empty acc
instance ParseGqlNestedAfterSpaceByHead "}" tail "" parentName innerRL accRL paramsIn accRL paramsIn tail

-- Close brace with field
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedAfterSpaceByHead "}" tail acc parentName innerRL accRL paramsIn (RL.Cons acc resultType accRL) paramsIn tail

-- Open brace: nested (object or union)
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL acc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 parentName innerRL (RL.Cons acc resultType accRL) paramsAfterNested outRL paramsOut restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead "{" tail acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Empty acc: continue
else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead h t "" parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Next field: emit current, continue
else instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  , Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" parentName innerRL (RL.Cons acc resultType accRL) paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAfterSpaceByHead h t acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- After args inside braces: what comes after field(args) inside { }
class
  ParseGqlNestedAfterArgs (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | rest acc innerRL accRL paramsIn -> outRL paramsOut restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAfterArgs "" acc parentName innerRL accRL paramsIn outRL paramsOut restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t acc parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAfterArgs rest acc parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Continue after nested inside braces
class
  ParseGqlNestedContinue (rest :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | rest innerRL accRL paramsIn -> outRL paramsOut restOut

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedContinue "" parentName innerRL accRL paramsIn outRL paramsOut restOut

else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedGo h t "" parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedContinue rest parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Continue after nested at top level
class
  ParseGqlContinue (rest :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | rest innerRL accRL paramsIn -> outRL paramsOut

instance ParseGqlContinue "" parentName innerRL accRL paramsIn accRL paramsIn
else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t "" parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlContinue rest parentName innerRL accRL paramsIn outRL paramsOut

-- After args: what comes after field(args) — could be { or space or end
class
  ParseGqlAfterArgs (rest :: Symbol) (acc :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | rest acc innerRL accRL paramsIn -> outRL paramsOut

-- End of string: scalar field
instance
  ( FindField parentName innerRL acc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAfterArgs "" acc parentName innerRL accRL paramsIn (RL.Cons acc resultType accRL) paramsIn

else instance
  ( Symbol.Cons h t rest
  , ParseGqlGo h t acc parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAfterArgs rest acc parentName innerRL accRL paramsIn outRL paramsOut

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Aliased field parser (top-level): parses one field after "alias: "
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class
  ParseGqlAliasedFieldGo (head :: Symbol) (tail :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | head tail fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut

-- Whitespace: field name done, check what follows
instance
  ( SkipSpaces tail rest
  , ParseGqlAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo " " tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo "\n" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo "\t" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo "\r" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- Open paren: args
else instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ExtractArgs fieldType argsRow
  , RowToList argsRow argsRL
  , ParseGqlArgs tail argsRL paramsIn paramsAfterArgs rest
  , ParseGqlAliasedAfterArgs rest fieldAcc alias parentName innerRL accRL paramsAfterArgs outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo "(" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- Open brace: nested selection
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL fieldAcc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 parentName innerRL (RL.Cons alias resultType accRL) paramsAfterNested outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo "{" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- End of string: emit scalar with alias
else instance
  ( Symbol.Append fieldAcc h fieldAcc'
  , FindField parentName innerRL fieldAcc' fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAliasedFieldGo h "" fieldAcc alias parentName innerRL accRL paramsIn (RL.Cons alias resultType accRL) paramsIn

-- Regular char: accumulate field name
else instance
  ( Symbol.Append fieldAcc h fieldAcc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlAliasedFieldGo nextH nextT fieldAcc' alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedFieldGo h tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- After space in aliased field: what follows the field name?
class
  ParseGqlAliasedAfterSpace (rest :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | rest fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut

-- End of string: emit scalar
instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAliasedAfterSpace "" fieldAcc alias parentName innerRL accRL paramsIn (RL.Cons alias resultType accRL) paramsIn

-- More input: check head
else instance
  ( Symbol.Cons h t rest
  , ParseGqlAliasedAfterSpaceByHead h t fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

class
  ParseGqlAliasedAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | head tail fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut

-- Open brace: nested
instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL fieldAcc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlContinue rest2 parentName innerRL (RL.Cons alias resultType accRL) paramsAfterNested outRL paramsOut
  ) =>
  ParseGqlAliasedAfterSpaceByHead "{" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- Open paren: args
else instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ExtractArgs fieldType argsRow
  , RowToList argsRow argsRL
  , ParseGqlArgs tail argsRL paramsIn paramsAfterArgs rest
  , ParseGqlAliasedAfterArgs rest fieldAcc alias parentName innerRL accRL paramsAfterArgs outRL paramsOut
  ) =>
  ParseGqlAliasedAfterSpaceByHead "(" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- Any other char: field is done (scalar), emit with alias, continue normal parsing
else instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ScalarResult fieldType resultType
  , ParseGqlGo h t "" parentName innerRL (RL.Cons alias resultType accRL) paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedAfterSpaceByHead h t fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- After args in aliased field (top-level)
class
  ParseGqlAliasedAfterArgs (rest :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type)
  | rest fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut

-- End of string: scalar
instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlAliasedAfterArgs "" fieldAcc alias parentName innerRL accRL paramsIn (RL.Cons alias resultType accRL) paramsIn

-- More input: continue as aliased field (could be { or space or next field)
else instance
  ( Symbol.Cons h t rest
  , ParseGqlAliasedFieldGo h t fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut
  ) =>
  ParseGqlAliasedAfterArgs rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Aliased field parser (nested): parses one field after "alias: " inside { }
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class
  ParseGqlNestedAliasedFieldGo (head :: Symbol) (tail :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol)
  | head tail fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut rest

-- Close brace: emit scalar with alias, done
instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedAliasedFieldGo "}" tail fieldAcc alias parentName innerRL accRL paramsIn (RL.Cons alias resultType accRL) paramsIn tail

-- Whitespace: field name done, check what follows
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo " " tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo "\n" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo "\t" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo "\r" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Comma: same as whitespace
else instance
  ( SkipSpaces tail rest
  , ParseGqlNestedAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo "," tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Open paren: args
else instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ExtractArgs fieldType argsRow
  , RowToList argsRow argsRL
  , ParseGqlArgs tail argsRL paramsIn paramsAfterArgs rest
  , ParseGqlNestedAliasedAfterArgs rest fieldAcc alias parentName innerRL accRL paramsAfterArgs outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo "(" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Open brace: nested selection
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL fieldAcc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 parentName innerRL (RL.Cons alias resultType accRL) paramsAfterNested outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedFieldGo "{" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- End of string: unclosed brace
else instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAliasedFieldGo h "" fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut rest

-- Regular char: accumulate field name
else instance
  ( Symbol.Append fieldAcc h fieldAcc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlNestedAliasedFieldGo nextH nextT fieldAcc' alias parentName innerRL accRL paramsIn outRL paramsOut rest
  ) =>
  ParseGqlNestedAliasedFieldGo h tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut rest

-- After space in nested aliased field
class
  ParseGqlNestedAliasedAfterSpace (rest :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | rest fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut restOut

-- End of string: unclosed
instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAliasedAfterSpace "" fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- More input: check head
else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedAliasedAfterSpaceByHead h t fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedAfterSpace rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

class
  ParseGqlNestedAliasedAfterSpaceByHead (head :: Symbol) (tail :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | head tail fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut restOut

-- Close brace: emit scalar with alias
instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ScalarResult fieldType resultType
  ) =>
  ParseGqlNestedAliasedAfterSpaceByHead "}" tail fieldAcc alias parentName innerRL accRL paramsIn (RL.Cons alias resultType accRL) paramsIn tail

-- Open brace: nested
else instance
  ( SkipSpaces tail rest
  , FindField parentName innerRL fieldAcc fieldType
  , UnwrapField fieldType childType
  , ParseGqlChild childType rest paramsIn nestedResult paramsAfterNested afterBrace
  , WrapResult fieldType nestedResult resultType
  , SkipSpaces afterBrace rest2
  , ParseGqlNestedContinue rest2 parentName innerRL (RL.Cons alias resultType accRL) paramsAfterNested outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedAfterSpaceByHead "{" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Open paren: args
else instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ExtractArgs fieldType argsRow
  , RowToList argsRow argsRL
  , ParseGqlArgs tail argsRL paramsIn paramsAfterArgs rest
  , ParseGqlNestedAliasedAfterArgs rest fieldAcc alias parentName innerRL accRL paramsAfterArgs outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedAfterSpaceByHead "(" tail fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- Any other char: field is done (scalar), emit with alias, continue normal nested parsing
else instance
  ( FindField parentName innerRL fieldAcc fieldType
  , ScalarResult fieldType resultType
  , ParseGqlNestedGo h t "" parentName innerRL (RL.Cons alias resultType accRL) paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedAfterSpaceByHead h t fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- After args in nested aliased field
class
  ParseGqlNestedAliasedAfterArgs (rest :: Symbol) (fieldAcc :: Symbol) (alias :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (restOut :: Symbol)
  | rest fieldAcc alias innerRL accRL paramsIn -> outRL paramsOut restOut

-- End of string: unclosed
instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlNestedAliasedAfterArgs "" fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- More input: continue as nested aliased field
else instance
  ( Symbol.Cons h t rest
  , ParseGqlNestedAliasedFieldGo h t fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlNestedAliasedAfterArgs rest fieldAcc alias parentName innerRL accRL paramsIn outRL paramsOut restOut

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Argument parser: parses "argName: $paramName, ..." inside ()
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- Look up an argument name in the field's args row
class FindArg (argsRL :: RL.RowList Type) (argName :: Symbol) (argType :: Type) | argsRL argName -> argType

instance
  Fail (Beside (Text "Unknown argument: ") (Quote argName)) =>
  FindArg RL.Nil argName argType
else instance FindArg (RL.Cons argName ty tail) argName ty
else instance FindArg tail argName ty => FindArg (RL.Cons other otherTy tail) argName ty

-- Entry point: skip spaces, start parsing arg pairs
class ParseGqlArgs (sym :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym argsRL paramsIn -> paramsOut rest

instance
  Fail (Text "Unclosed '(' — expected ')'") =>
  ParseGqlArgs "" argsRL paramsIn paramsOut rest

else instance
  ( SkipSpaces sym sym'
  , ParseGqlArgsStart sym' argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgs sym argsRL paramsIn paramsOut rest

-- After leading whitespace: either ) or start accumulating argName
class ParseGqlArgsStart (sym :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym argsRL paramsIn -> paramsOut rest

instance
  Fail (Text "Unclosed '(' — expected ')'") =>
  ParseGqlArgsStart "" argsRL paramsIn paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlArgsGo h t "" argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgsStart sym argsRL paramsIn paramsOut rest

-- Char-by-char argName accumulation
class ParseGqlArgsGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | head tail acc argsRL paramsIn -> paramsOut rest

-- ) with empty acc: empty arg list
instance ParseGqlArgsGo ")" tail "" argsRL paramsIn paramsIn tail

-- : after argName: move to value parsing
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgValue rest acc argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlArgsGo ":" tail acc argsRL paramsIn paramsOut rest2

-- Whitespace before colon: skip
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgsColon rest acc argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlArgsGo " " tail acc argsRL paramsIn paramsOut rest2
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgsColon rest acc argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlArgsGo "\n" tail acc argsRL paramsIn paramsOut rest2
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgsColon rest acc argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlArgsGo "\t" tail acc argsRL paramsIn paramsOut rest2
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgsColon rest acc argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlArgsGo "\r" tail acc argsRL paramsIn paramsOut rest2

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlArgsGo nextH nextT acc' argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgsGo h tail acc argsRL paramsIn paramsOut rest

-- Expect colon after whitespace
class ParseGqlArgsColon (sym :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym argName argsRL paramsIn -> paramsOut rest

instance
  Fail (Text "Expected ':' after argument name") =>
  ParseGqlArgsColon "" argName argsRL paramsIn paramsOut rest

else instance
  ( SkipSpaces tail rest
  , ParseGqlArgValue rest argName argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlArgsColon sym argName argsRL paramsIn paramsOut rest2

-- After ":", expect "$" then param name
class ParseGqlArgValue (sym :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym argName argsRL paramsIn -> paramsOut rest

instance
  Fail (Text "Expected '$' parameter reference after ':'") =>
  ParseGqlArgValue "" argName argsRL paramsIn paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlArgValueHead h t argName argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgValue sym argName argsRL paramsIn paramsOut rest

class ParseGqlArgValueHead (head :: Symbol) (tail :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | head tail argName argsRL paramsIn -> paramsOut rest

-- "$": variable reference
instance
  ( ParseGqlParamName tail argName argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgValueHead "$" tail argName argsRL paramsIn paramsOut rest

-- String literal: skip to closing quote
else instance
  ( FindArg argsRL argName argType
  , ParseGqlSkipStringBody tail afterString
  , Symbol.Cons h2 t2 afterString
  , ParseGqlLiteralSkip h2 t2 argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgValueHead "\"" tail argName argsRL paramsIn paramsOut rest

-- Bareword literal: true, false, null, 123, 3.14, ENUM, etc.
else instance
  ( FindArg argsRL argName argType
  , ParseGqlLiteralSkip h tail argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgValueHead h tail argName argsRL paramsIn paramsOut rest

-- Accumulate param name after "$"
class ParseGqlParamName (sym :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym argName argsRL paramsIn -> paramsOut rest

instance
  Fail (Text "Expected parameter name after '$'") =>
  ParseGqlParamName "" argName argsRL paramsIn paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlParamNameGo h t "" argName argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlParamName sym argName argsRL paramsIn paramsOut rest

class ParseGqlParamNameGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | head tail acc argName argsRL paramsIn -> paramsOut rest

-- ")" ends param name and arg list
instance
  ( FindArg argsRL argName argType
  ) =>
  ParseGqlParamNameGo ")" tail acc argName argsRL paramsIn (RL.Cons acc argType paramsIn) tail

-- "," ends param name, continue to next arg
else instance
  ( FindArg argsRL argName argType
  , SkipSpaces tail rest
  , ParseGqlArgsStart rest argsRL (RL.Cons acc argType paramsIn) paramsOut rest2
  ) =>
  ParseGqlParamNameGo "," tail acc argName argsRL paramsIn paramsOut rest2

-- Space after param name: skip, expect "," or ")"
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgSep rest acc argName argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlParamNameGo " " tail acc argName argsRL paramsIn paramsOut rest2

-- End of string in middle of param name
else instance
  ( Symbol.Append acc h acc'
  , FindArg argsRL argName argType
  , Fail (Text "Unclosed '(' — expected ')'")
  ) =>
  ParseGqlParamNameGo h "" acc argName argsRL paramsIn paramsOut rest

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseGqlParamNameGo nextH nextT acc' argName argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlParamNameGo h tail acc argName argsRL paramsIn paramsOut rest

-- After param name + whitespace, expect "," or ")"
class ParseGqlArgSep (sym :: Symbol) (paramAcc :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym paramAcc argName argsRL paramsIn -> paramsOut rest

instance
  Fail (Text "Expected ',' or ')' after parameter name") =>
  ParseGqlArgSep "" paramAcc argName argsRL paramsIn paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlArgSepHead h t paramAcc argName argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlArgSep sym paramAcc argName argsRL paramsIn paramsOut rest

class ParseGqlArgSepHead (head :: Symbol) (tail :: Symbol) (paramAcc :: Symbol) (argName :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | head tail paramAcc argName argsRL paramsIn -> paramsOut rest

-- ")" ends arg list
instance
  ( FindArg argsRL argName argType
  ) =>
  ParseGqlArgSepHead ")" tail paramAcc argName argsRL paramsIn (RL.Cons paramAcc argType paramsIn) tail

-- "," continue to next arg
else instance
  ( FindArg argsRL argName argType
  , SkipSpaces tail rest
  , ParseGqlArgsStart rest argsRL (RL.Cons paramAcc argType paramsIn) paramsOut rest2
  ) =>
  ParseGqlArgSepHead "," tail paramAcc argName argsRL paramsIn paramsOut rest2

else instance
  Fail (Text "Expected ',' or ')' after parameter name") =>
  ParseGqlArgSepHead h tail paramAcc argName argsRL paramsIn paramsOut rest

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Literal argument value parsing
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- Skip string body until closing quote
class ParseGqlSkipStringBody (sym :: Symbol) (rest :: Symbol) | sym -> rest

instance Fail (Text "Unclosed string literal in argument") => ParseGqlSkipStringBody "" rest
else instance (Symbol.Cons h t sym, ParseGqlSkipStringBodyGo h t rest) => ParseGqlSkipStringBody sym rest

class ParseGqlSkipStringBodyGo (head :: Symbol) (tail :: Symbol) (rest :: Symbol) | head tail -> rest

-- Closing quote
instance ParseGqlSkipStringBodyGo "\"" tail tail
-- Backslash: skip next char
else instance (Symbol.Cons escaped t2 tail, ParseGqlSkipStringBody t2 rest) => ParseGqlSkipStringBodyGo "\\" tail rest
-- Any other char
else instance ParseGqlSkipStringBody tail rest => ParseGqlSkipStringBodyGo h tail rest

-- Skip a literal bareword value char-by-char until terminator
class
  ParseGqlLiteralSkip (head :: Symbol) (tail :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol)
  | head tail argsRL paramsIn -> paramsOut rest

-- ")": end of arg list
instance ParseGqlLiteralSkip ")" tail argsRL paramsIn paramsIn tail
-- ",": continue to next arg
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgsStart rest argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlLiteralSkip "," tail argsRL paramsIn paramsOut rest2
-- Whitespace after value: expect "," or ")"
else instance
  ( SkipSpaces tail rest
  , ParseGqlLiteralSep rest argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlLiteralSkip " " tail argsRL paramsIn paramsOut rest2
else instance
  ( SkipSpaces tail rest
  , ParseGqlLiteralSep rest argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlLiteralSkip "\n" tail argsRL paramsIn paramsOut rest2
else instance
  ( SkipSpaces tail rest
  , ParseGqlLiteralSep rest argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlLiteralSkip "\t" tail argsRL paramsIn paramsOut rest2
else instance
  ( SkipSpaces tail rest
  , ParseGqlLiteralSep rest argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlLiteralSkip "\r" tail argsRL paramsIn paramsOut rest2
-- End of string: unclosed
else instance
  Fail (Text "Unclosed '(' — expected ')'") =>
  ParseGqlLiteralSkip h "" argsRL paramsIn paramsOut rest
-- Any other char: keep skipping
else instance
  ( Symbol.Cons h2 t2 tail
  , ParseGqlLiteralSkip h2 t2 argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlLiteralSkip h tail argsRL paramsIn paramsOut rest

-- After space following literal value, expect "," or ")"
class
  ParseGqlLiteralSep (sym :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol)
  | sym argsRL paramsIn -> paramsOut rest

instance Fail (Text "Expected ',' or ')' after literal value") => ParseGqlLiteralSep "" argsRL paramsIn paramsOut rest
else instance
  ( Symbol.Cons h t sym
  , ParseGqlLiteralSepHead h t argsRL paramsIn paramsOut rest
  ) =>
  ParseGqlLiteralSep sym argsRL paramsIn paramsOut rest

class
  ParseGqlLiteralSepHead (head :: Symbol) (tail :: Symbol) (argsRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol)
  | head tail argsRL paramsIn -> paramsOut rest

instance ParseGqlLiteralSepHead ")" tail argsRL paramsIn paramsIn tail
else instance
  ( SkipSpaces tail rest
  , ParseGqlArgsStart rest argsRL paramsIn paramsOut rest2
  ) =>
  ParseGqlLiteralSepHead "," tail argsRL paramsIn paramsOut rest2
else instance
  Fail (Text "Expected ',' or ')' after literal value") =>
  ParseGqlLiteralSepHead h tail argsRL paramsIn paramsOut rest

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

instance UnwrapField a child => UnwrapField (Described desc a) child
else instance UnwrapField a child => UnwrapField (Cost cost a) child
else instance UnwrapField a child => UnwrapField (MaxAge n unit a) child
else instance UnwrapField a child => UnwrapField (Private a) child
else instance UnwrapField a child => UnwrapField (Query args a) child
else instance UnwrapField a child => UnwrapField (Mutation args a) child
else instance UnwrapField a child => UnwrapField (Subscription a) child
else instance UnwrapField a child => UnwrapField (Om ctx errs a) child
else instance UnwrapField a child => UnwrapField (Array a) child
else instance UnwrapField a child => UnwrapField (Maybe a) child
else instance UnwrapField a child => UnwrapField (Record args -> a) child
else instance UnwrapField a a

class ChildRecord (childType :: Type) (childName :: Symbol) (childInner :: Row Type) | childType -> childName childInner

instance ChildRecord (Record inner) "Object" inner
-- Structural: GqlObject_ wrapping a bare Record
else instance IsSymbol name => ChildRecord (GqlObject_ name (Record inner)) name inner
-- Structural: GqlObject_ wrapping a Newtype over Record
else instance (IsSymbol name, Newtype a (Record inner)) => ChildRecord (GqlObject_ name a) name inner
-- IsGql catch-all for backwards compatibility
else instance (Newtype a (Record inner), IsGql kind name a) => ChildRecord a name inner

class ScalarResult (fieldType :: Type) (resultType :: Type) | fieldType -> resultType

instance ScalarResult a r => ScalarResult (Described desc a) r
else instance ScalarResult a r => ScalarResult (Cost cost a) r
else instance ScalarResult a r => ScalarResult (MaxAge n unit a) r
else instance ScalarResult a r => ScalarResult (Private a) r
else instance ScalarResult String String
else instance ScalarResult Int Int
else instance ScalarResult Number Number
else instance ScalarResult Boolean Boolean
else instance ScalarResult a r => ScalarResult (Maybe a) (Maybe r)
else instance ScalarResult a r => ScalarResult (Query args a) r
else instance ScalarResult a r => ScalarResult (Mutation args a) r
else instance ScalarResult a r => ScalarResult (Subscription a) r
else instance ScalarResult a r => ScalarResult (Om ctx errs a) r
else instance ScalarResult a r => ScalarResult (Record args -> a) r
else instance ScalarResult a a

class WrapResult (fieldType :: Type) (selResult :: Type) (resultType :: Type) | fieldType selResult -> resultType

instance WrapResult a selResult resultType => WrapResult (Described desc a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Cost cost a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (MaxAge n unit a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Private a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Query args a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Mutation args a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Subscription a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Om ctx errs a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Record args -> a) selResult resultType
else instance WrapResult a selResult resultType => WrapResult (Array a) selResult (Array resultType)
else instance WrapResult a selResult resultType => WrapResult (Maybe a) selResult (Maybe resultType)
else instance WrapResult a selResult selResult


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Argument extraction from schema field types
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class ExtractArgs (fieldType :: Type) (args :: Row Type) | fieldType -> args

instance ExtractArgs a args => ExtractArgs (Described desc a) args
else instance ExtractArgs a args => ExtractArgs (Cost cost a) args
else instance ExtractArgs a args => ExtractArgs (MaxAge n unit a) args
else instance ExtractArgs a args => ExtractArgs (Private a) args
else instance ExtractArgs (Query (Record args) a) args
else instance ExtractArgs (Mutation (Record args) a) args
else instance ExtractArgs (Query Unit a) ()
else instance ExtractArgs (Mutation Unit a) ()
else instance ExtractArgs (Subscription a) ()
else instance ExtractArgs a ()

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Union support: fragment spread parsing
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- Resolve child type kind for dispatch
class ChildKind (a :: Type) (kind :: Type) | a -> kind

instance ChildKind (Record inner) Unit
else instance ChildKind (GqlObject_ name a) Gql.Object
else instance ChildKind (GqlEnum_ name a) Gql.Enum
else instance ChildKind (GqlUnion_ name a) Union
else instance (IsGql kind name a) => ChildKind a kind

-- Dispatch on child kind to parse nested selection
-- nestedResult is the final wrapped type: GqlUnion row for unions, Record row for objects
class ParseGqlChild (childType :: Type) (sym :: Symbol) (paramsIn :: RL.RowList Type) (nestedResult :: Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | childType sym paramsIn -> nestedResult paramsOut rest

instance
  ( ChildKind childType kind
  , ParseGqlChildByKind kind childType sym paramsIn nestedResult paramsOut rest
  ) =>
  ParseGqlChild childType sym paramsIn nestedResult paramsOut rest

class ParseGqlChildByKind (kind :: Type) (childType :: Type) (sym :: Symbol) (paramsIn :: RL.RowList Type) (nestedResult :: Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | kind childType sym paramsIn -> nestedResult paramsOut rest

-- Single union branch unwraps to plain record; multiple branches produce GqlUnion
class UnionResult (nestedRL :: RL.RowList Type) (result :: Type) | nestedRL -> result

instance UnionResult (RL.Cons name ty RL.Nil) ty

else instance
  ListToRow (RL.Cons name1 ty1 (RL.Cons name2 ty2 rest)) row
  => UnionResult (RL.Cons name1 ty1 (RL.Cons name2 ty2 rest)) (GqlUnion row)

-- Structural: GqlUnion_ wrapping bare Variant
instance
  ( RowToList row rl
  , ParseGqlUnionNested sym rl RL.Nil paramsIn nestedRL paramsOut rest
  , UnionResult nestedRL nestedResult
  ) =>
  ParseGqlChildByKind Union (GqlUnion_ name (Variant row)) sym paramsIn nestedResult paramsOut rest

-- Structural: GqlUnion_ wrapping Newtype over Variant
else instance
  ( Newtype a (Variant row)
  , RowToList row rl
  , ParseGqlUnionNested sym rl RL.Nil paramsIn nestedRL paramsOut rest
  , UnionResult nestedRL nestedResult
  ) =>
  ParseGqlChildByKind Union (GqlUnion_ name a) sym paramsIn nestedResult paramsOut rest

-- Union child: parse fragment spreads; single branch unwraps, multiple branches produce GqlUnion
else instance
  ( Newtype a (Variant row)
  , RowToList row rl
  , ParseGqlUnionNested sym rl RL.Nil paramsIn nestedRL paramsOut rest
  , UnionResult nestedRL nestedResult
  ) =>
  ParseGqlChildByKind Union a sym paramsIn nestedResult paramsOut rest

-- Structural: GqlObject_ wrapping bare Record
else instance
  ( IsSymbol name
  , RowToList inner childInnerRL
  , ParseGqlNested sym name childInnerRL RL.Nil paramsIn nestedRL paramsOut rest
  , ListToRow nestedRL nestedRow
  ) =>
  ParseGqlChildByKind Gql.Object (GqlObject_ name (Record inner)) sym paramsIn (Record nestedRow) paramsOut rest

-- Structural: GqlObject_ wrapping Newtype over Record
else instance
  ( IsSymbol name
  , Newtype a (Record inner)
  , RowToList inner childInnerRL
  , ParseGqlNested sym name childInnerRL RL.Nil paramsIn nestedRL paramsOut rest
  , ListToRow nestedRL nestedRow
  ) =>
  ParseGqlChildByKind Gql.Object (GqlObject_ name a) sym paramsIn (Record nestedRow) paramsOut rest

-- Object child (plain record, no IsGql)
else instance
  ( RowToList inner childInnerRL
  , ParseGqlNested sym "Object" childInnerRL RL.Nil paramsIn nestedRL paramsOut rest
  , ListToRow nestedRL nestedRow
  ) =>
  ParseGqlChildByKind Unit (Record inner) sym paramsIn (Record nestedRow) paramsOut rest

-- Object child (newtype with IsGql): parse fields normally
else instance
  ( Newtype a (Record inner)
  , IsGql kind name a
  , RowToList inner childInnerRL
  , ParseGqlNested sym name childInnerRL RL.Nil paramsIn nestedRL paramsOut rest
  , ListToRow nestedRL nestedRow
  ) =>
  ParseGqlChildByKind kind a sym paramsIn (Record nestedRow) paramsOut rest

-- Lowercase the first character of a Symbol: "User" -> "user"
class LowercaseFirst (input :: Symbol) (output :: Symbol) | input -> output

instance
  ( Symbol.Cons h t input
  , LowercaseChar h lh
  , Symbol.Append lh t output
  ) =>
  LowercaseFirst input output

class LowercaseChar (upper :: Symbol) (lower :: Symbol) | upper -> lower

instance LowercaseChar "A" "a"
else instance LowercaseChar "B" "b"
else instance LowercaseChar "C" "c"
else instance LowercaseChar "D" "d"
else instance LowercaseChar "E" "e"
else instance LowercaseChar "F" "f"
else instance LowercaseChar "G" "g"
else instance LowercaseChar "H" "h"
else instance LowercaseChar "I" "i"
else instance LowercaseChar "J" "j"
else instance LowercaseChar "K" "k"
else instance LowercaseChar "L" "l"
else instance LowercaseChar "M" "m"
else instance LowercaseChar "N" "n"
else instance LowercaseChar "O" "o"
else instance LowercaseChar "P" "p"
else instance LowercaseChar "Q" "q"
else instance LowercaseChar "R" "r"
else instance LowercaseChar "S" "s"
else instance LowercaseChar "T" "t"
else instance LowercaseChar "U" "u"
else instance LowercaseChar "V" "v"
else instance LowercaseChar "W" "w"
else instance LowercaseChar "X" "x"
else instance LowercaseChar "Y" "y"
else instance LowercaseChar "Z" "z"
else instance LowercaseChar c c

-- Find a union member type by its label in a Variant RowList
class FindVariantMember (typeName :: Symbol) (rl :: RL.RowList Type) (memberType :: Type) | typeName rl -> memberType

instance FindVariantMember name (RL.Cons name ty tail) ty
else instance FindVariantMember name tail result => FindVariantMember name (RL.Cons other otherTy tail) result
else instance
  Fail (Beside (Text "Union has no member named ") (Quote name)) =>
  FindVariantMember name RL.Nil result

-- Parse inside braces of a union-typed field: "... on User { name } ... on Post { title } }"
class ParseGqlUnionNested (sym :: Symbol) (rl :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym rl accRL paramsIn -> outRL paramsOut rest

instance
  Fail (Text "Unclosed '{' — expected '}'") =>
  ParseGqlUnionNested "" rl accRL paramsIn outRL paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlUnionNestedGo h t rl accRL paramsIn outRL paramsOut rest
  ) =>
  ParseGqlUnionNested sym rl accRL paramsIn outRL paramsOut rest

class ParseGqlUnionNestedGo (head :: Symbol) (tail :: Symbol) (rl :: RL.RowList Type) (accRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | head tail rl accRL paramsIn -> outRL paramsOut rest

-- Close brace: done
instance ParseGqlUnionNestedGo "}" tail rl accRL paramsIn accRL paramsIn tail

-- Whitespace: skip
else instance
  ( SkipSpaces tail rest
  , ParseGqlUnionNested rest rl accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlUnionNestedGo " " tail rl accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlUnionNested rest rl accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlUnionNestedGo "\n" tail rl accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlUnionNested rest rl accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlUnionNestedGo "\t" tail rl accRL paramsIn outRL paramsOut restOut
else instance
  ( SkipSpaces tail rest
  , ParseGqlUnionNested rest rl accRL paramsIn outRL paramsOut restOut
  ) =>
  ParseGqlUnionNestedGo "\r" tail rl accRL paramsIn outRL paramsOut restOut

-- Dot: start of "... on Type { fields }"
else instance
  ( SkipDotDotOn tail afterOn
  , ParseFragmentTypeName afterOn typeName afterTypeName
  , FindVariantMember typeName rl memberType
  , ChildRecord memberType memberName memberInner
  , LowercaseFirst memberName lcMemberName
  , RowToList memberInner memberInnerRL
  , SkipSpaces afterTypeName rest
  , ParseGqlUnionBrace rest memberName memberInnerRL paramsIn fragmentRL paramsAfterFrag afterBrace
  , ListToRow fragmentRL fragmentRow
  , SkipSpaces afterBrace rest2
  , ParseGqlUnionNested rest2 rl (RL.Cons lcMemberName (Record fragmentRow) accRL) paramsAfterFrag outRL paramsOut restOut
  ) =>
  ParseGqlUnionNestedGo "." tail rl accRL paramsIn outRL paramsOut restOut

-- Anything else inside union braces is an error
else instance
  Fail (Text "Expected '... on Type { fields }' inside union selection") =>
  ParseGqlUnionNestedGo h tail rl accRL paramsIn outRL paramsOut rest

-- Expect "{" and parse nested fields for a fragment branch
class ParseGqlUnionBrace (sym :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | sym parentName innerRL paramsIn -> outRL paramsOut rest

instance
  Fail (Text "Expected '{' after type name in fragment spread") =>
  ParseGqlUnionBrace "" parentName innerRL paramsIn outRL paramsOut rest

else instance
  ( Symbol.Cons h t sym
  , ParseGqlUnionBraceGo h t parentName innerRL paramsIn outRL paramsOut rest
  ) =>
  ParseGqlUnionBrace sym parentName innerRL paramsIn outRL paramsOut rest

class ParseGqlUnionBraceGo (head :: Symbol) (tail :: Symbol) (parentName :: Symbol) (innerRL :: RL.RowList Type) (paramsIn :: RL.RowList Type) (outRL :: RL.RowList Type) (paramsOut :: RL.RowList Type) (rest :: Symbol) | head tail parentName innerRL paramsIn -> outRL paramsOut rest

instance
  ( SkipSpaces tail rest
  , ParseGqlNested rest parentName innerRL RL.Nil paramsIn outRL paramsOut rest2
  ) =>
  ParseGqlUnionBraceGo "{" tail parentName innerRL paramsIn outRL paramsOut rest2

else instance
  Fail (Text "Expected '{' after type name in fragment spread") =>
  ParseGqlUnionBraceGo h tail parentName innerRL paramsIn outRL paramsOut rest

-- Skip ".. on " after seeing first "."
-- Input: ".. on User { ... }" (after first dot consumed)
-- Output: "User { ... }"
class SkipDotDotOn (sym :: Symbol) (rest :: Symbol) | sym -> rest

instance
  Fail (Text "Expected '... on Type'") =>
  SkipDotDotOn "" rest

else instance
  ( Symbol.Cons h t sym
  , SkipDotDotOn1 h t rest
  ) =>
  SkipDotDotOn sym rest

-- Expect second "."
class SkipDotDotOn1 (head :: Symbol) (tail :: Symbol) (rest :: Symbol) | head tail -> rest

instance
  ( Symbol.Cons h t tail
  , SkipDotDotOn2 h t rest
  ) =>
  SkipDotDotOn1 "." tail rest

else instance
  Fail (Text "Expected '... on Type'") =>
  SkipDotDotOn1 h tail rest

-- Expect space after "..."
class SkipDotDotOn2 (head :: Symbol) (tail :: Symbol) (rest :: Symbol) | head tail -> rest

instance
  ( SkipSpaces tail rest'
  , SkipOnKeyword rest' rest
  ) =>
  SkipDotDotOn2 "." tail rest

else instance
  Fail (Text "Expected '... on Type'") =>
  SkipDotDotOn2 h tail rest

-- Skip "on " keyword
class SkipOnKeyword (sym :: Symbol) (rest :: Symbol) | sym -> rest

instance
  Fail (Text "Expected 'on' keyword after '...'") =>
  SkipOnKeyword "" rest

else instance
  ( Symbol.Cons h t sym
  , SkipOnKeyword1 h t rest
  ) =>
  SkipOnKeyword sym rest

-- Expect "o"
class SkipOnKeyword1 (head :: Symbol) (tail :: Symbol) (rest :: Symbol) | head tail -> rest

instance
  ( Symbol.Cons h t tail
  , SkipOnKeyword2 h t rest
  ) =>
  SkipOnKeyword1 "o" tail rest

else instance
  Fail (Text "Expected 'on' keyword after '...'") =>
  SkipOnKeyword1 h tail rest

-- Expect "n"
class SkipOnKeyword2 (head :: Symbol) (tail :: Symbol) (rest :: Symbol) | head tail -> rest

instance
  ( SkipSpaces tail rest
  ) =>
  SkipOnKeyword2 "n" tail rest

else instance
  Fail (Text "Expected 'on' keyword after '...'") =>
  SkipOnKeyword2 h tail rest

-- Parse fragment type name until "{" or space
class ParseFragmentTypeName (sym :: Symbol) (typeName :: Symbol) (rest :: Symbol) | sym -> typeName rest

instance
  Fail (Text "Expected type name after '... on'") =>
  ParseFragmentTypeName "" typeName rest

else instance
  ( Symbol.Cons h t sym
  , ParseFragmentTypeNameGo h t "" typeName rest
  ) =>
  ParseFragmentTypeName sym typeName rest

class ParseFragmentTypeNameGo (head :: Symbol) (tail :: Symbol) (acc :: Symbol) (typeName :: Symbol) (rest :: Symbol) | head tail acc -> typeName rest

-- Whitespace: type name done, rest is remainder
instance ParseFragmentTypeNameGo " " tail acc acc tail
else instance ParseFragmentTypeNameGo "\n" tail acc acc tail
else instance ParseFragmentTypeNameGo "\t" tail acc acc tail
else instance ParseFragmentTypeNameGo "\r" tail acc acc tail

-- Open brace: type name done, put brace back
else instance
  ( Symbol.Cons "{" tail rest
  ) =>
  ParseFragmentTypeNameGo "{" tail acc acc rest

-- End of string with accumulated name
else instance
  ( Symbol.Append acc h acc'
  ) =>
  ParseFragmentTypeNameGo h "" acc acc' ""

-- Regular char: accumulate
else instance
  ( Symbol.Append acc h acc'
  , Symbol.Cons nextH nextT tail
  , ParseFragmentTypeNameGo nextH nextT acc' typeName rest
  ) =>
  ParseFragmentTypeNameGo h tail acc typeName rest

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Symbol utilities
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class AssertNonEmpty :: Symbol -> Constraint
class AssertNonEmpty sym

instance Fail (Text "Expected alias name before ':'") => AssertNonEmpty ""
else instance AssertNonEmpty sym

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
else instance SkipSpaces tail result => SkipSpacesGo "\n" tail result
else instance SkipSpaces tail result => SkipSpacesGo "\t" tail result
else instance SkipSpaces tail result => SkipSpacesGo "\r" tail result
else instance Symbol.Cons head tail result => SkipSpacesGo head tail result
