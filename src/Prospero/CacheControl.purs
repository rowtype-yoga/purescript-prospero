module Prospero.CacheControl
  ( cacheControl
  , cacheControlFor
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Int (round)
import Data.Newtype (unwrap)
import Foreign.Object as Object
import Data.Maybe (Maybe(..))
import Data.Time.Duration (Seconds)
import Data.Tuple.Nested ((/\))
import Prospero.Execution (Selection(..))
import Prospero.Parser (parseQuery)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Types (GqlType(..))
import Prospero.Types as T
import Prospero.Wrapper (Wrapper(..))

cacheControlFor :: forall ctx errs gql. { query :: GqlType | gql } -> Wrapper ctx errs
cacheControlFor schema = cacheControl schema.query

cacheControl :: forall ctx errs. GqlType -> Wrapper ctx errs
cacheControl schemaType = WrapOverall \inner queryStr -> do
  resp <- inner queryStr
  let
    selections = case parseQuery queryStr of
      Right sels -> sels
      Left _ -> []
  let hint = collectHints schemaType selections
  if hint.maxAge == Nothing && not hint.isPrivate then pure resp
  else do
    let
      ext = ObjectValue
        ( Object.fromFoldable
            ( [ "scope" /\ StringValue (if hint.isPrivate then "PRIVATE" else "PUBLIC") ]
                <> case hint.maxAge of
                  Just ma -> [ "maxAge" /\ IntValue (round (unwrap ma)) ]
                  Nothing -> []
            )
        )
    pure (resp { extensions = Object.insert "cacheControl" ext resp.extensions })

type Hint = { maxAge :: Maybe Seconds, isPrivate :: Boolean }

emptyHint :: Hint
emptyHint = { maxAge: Nothing, isPrivate: false }

mergeHint :: Hint -> Hint -> Hint
mergeHint a b =
  { maxAge: case a.maxAge /\ b.maxAge of
      Just ma /\ Just mb -> Just (min ma mb)
      Just ma /\ Nothing -> Just ma
      Nothing /\ Just mb -> Just mb
      Nothing /\ Nothing -> Nothing
  , isPrivate: a.isPrivate || b.isPrivate
  }

collectHints :: GqlType -> Array Selection -> Hint
collectHints schemaType selections = Array.foldl (\acc sel -> mergeHint acc (selHint sel)) emptyHint selections
  where
  selHint = case _ of
    Field fi subs -> fieldHint fi.fieldName subs
    FieldWithArgs fi _ subs -> fieldHint fi.fieldName subs

  fieldHint name subs = case lookupField name schemaType of
    Nothing -> emptyHint
    Just field -> do
      let hint = { maxAge: field.maxAge, isPrivate: field.isPrivate }
      let childHint = collectHints field."type" subs
      mergeHint hint childHint

lookupField :: String -> GqlType -> Maybe T.GqlField
lookupField name = case _ of
  NonNullType inner -> lookupField name inner
  NamedType r -> Array.find (\f -> f.name == name) r.fields
  ListType inner -> lookupField name inner
