module Prospero.Om where

import Prelude

import Data.Array.NonEmpty (NonEmptyArray)
import Data.Maybe (Maybe)
import Data.Symbol (class IsSymbol)
import Prim.RowList (class RowToList)
import Prospero.Client (class ParseGql, class RecordRow, ClientError, QueryClient, QueryResult(..), query) as Client
import Type.RowList (class ListToRow)
import Yoga.JSON (class ReadForeign)
import Yoga.Om (Om, ask, fromAff, throw)

query
  :: forall @q @fields qRow qRL resultRL result
   . Client.RecordRow q qRow
  => RowToList qRow qRL
  => Client.ParseGql fields "Query" qRL resultRL
  => ListToRow resultRL result
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array Client.ClientError) }
  => IsSymbol fields
  => Om
       { client :: Client.QueryClient q }
       (queryError :: NonEmptyArray Client.ClientError)
       (Record result)
query = do
  { client } <- ask
  result <- Client.query @fields client # fromAff
  case result of
    Client.Success d -> pure d
    Client.PartialSuccess d _ -> pure d
    Client.Failure errs -> throw { queryError: errs }

queryStrict
  :: forall @q @fields qRow qRL resultRL result
   . Client.RecordRow q qRow
  => RowToList qRow qRL
  => Client.ParseGql fields "Query" qRL resultRL
  => ListToRow resultRL result
  => ReadForeign { "data" :: Maybe (Record result), errors :: Maybe (Array Client.ClientError) }
  => IsSymbol fields
  => Om
       { client :: Client.QueryClient q }
       ( queryError :: NonEmptyArray Client.ClientError
       , queryWarning :: NonEmptyArray Client.ClientError
       )
       (Record result)
queryStrict = do
  { client } <- ask
  result <- Client.query @fields client # fromAff
  case result of
    Client.Success d -> pure d
    Client.PartialSuccess _ errs -> throw { queryWarning: errs }
    Client.Failure errs -> throw { queryError: errs }
