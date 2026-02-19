module Prospero.Om where

import Prelude

import Data.Array.NonEmpty (NonEmptyArray)
import Data.Maybe (Maybe)
import Data.Symbol (class IsSymbol)
import Prim.RowList (class RowToList)
import Prospero.Client (class ParseGql, class RecordRow, ClientError, QueryResult(..), runQuery) as Client
import Type.RowList (class ListToRow)
import Yoga.JSON (class ReadForeign, class WriteForeign)
import Yoga.Om (Om, ask, toOm, throw, onError)

query
  :: forall @q @fields qRow qRL resultRL paramsRL result
   . Client.RecordRow q qRow
  => RowToList qRow qRL
  => Client.ParseGql fields "Query" qRL resultRL paramsRL
  => ListToRow resultRL result
  => ListToRow paramsRL ()
  => WriteForeign {}
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array Client.ClientError) }
  => IsSymbol fields
  => Om
       { url :: String }
       ( queryError :: NonEmptyArray Client.ClientError
       , partialSuccess :: { data :: Record result, errors :: NonEmptyArray Client.ClientError }
       )
       (Record result)
query = do
  { url } <- ask
  result <- Client.runQuery @q @fields url {} # toOm
  case result of
    Client.Success d -> pure d
    Client.PartialSuccess d errs -> throw { partialSuccess: { "data": d, errors: errs } }
    Client.Failure errs -> throw { queryError: errs }

recoverPartialSuccess
  :: forall ctx errs result
   . Om ctx ( partialSuccess :: { "data" :: result, errors :: NonEmptyArray Client.ClientError } | errs ) result
  -> Om ctx errs result
recoverPartialSuccess = onError @"partialSuccess" \{ "data": d } -> pure d
