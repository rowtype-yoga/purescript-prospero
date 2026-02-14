module Prospero.SDL
  ( toSDL
  ) where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Data.String.Common (joinWith)
import Prospero.RootResolver (Schema)
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T

toSDL :: forall ctx errs schemaGql. Schema ctx errs schemaGql -> String
toSDL schema = do
  let queryDecls = collectDeclarations schema.query
  let
    mutationDecls = case schema.mutation of
      Nothing -> []
      Just m -> collectDeclarations m
  let allDecls = Array.nub (queryDecls <> mutationDecls)
  joinWith "\n\n" allDecls

collectDeclarations :: GqlType -> Array String
collectDeclarations = case _ of
  NonNullType inner -> collectDeclarations inner
  ListType inner -> collectDeclarations inner
  NamedType { kind: Object, name, fields } -> do
    let fieldDecls = Array.concatMap collectFieldDeclarations fields
    let rendered = renderObjectType name fields
    Array.cons rendered fieldDecls
  NamedType { kind: Enum, name, enumValues } ->
    [ renderEnumType name enumValues ]
  NamedType { kind: Union, name, possibleTypes } ->
    [ renderUnionType name possibleTypes ]
  NamedType _ -> []

collectFieldDeclarations :: T.GqlField -> Array String
collectFieldDeclarations field =
  collectDeclarations field."type"
    <> Array.concatMap (\arg -> collectDeclarations arg."type") field.args

renderObjectType :: String -> Array T.GqlField -> String
renderObjectType name fields = do
  let renderedFields = map renderField fields
  "type " <> name <> " {\n" <> joinWith "\n" renderedFields <> "\n}"

renderEnumType :: String -> Array String -> String
renderEnumType name values =
  "enum " <> name <> " {\n" <> joinWith "\n" (map (\v -> "  " <> v) values) <> "\n}"

renderUnionType :: String -> Array String -> String
renderUnionType name members =
  "union " <> name <> " = " <> joinWith " | " members

renderField :: T.GqlField -> String
renderField field = do
  let args = renderArgs field.args
  "  " <> field.name <> args <> ": " <> renderTypeRef field."type"

renderArgs :: Array T.GqlInputValue -> String
renderArgs args
  | Array.null args = ""
  | otherwise = "(" <> joinWith ", " (map renderArg args) <> ")"

renderArg :: T.GqlInputValue -> String
renderArg arg = arg.name <> ": " <> renderTypeRef arg."type"

renderTypeRef :: GqlType -> String
renderTypeRef = case _ of
  NonNullType inner -> renderTypeRefInner inner <> "!"
  other -> renderTypeRefInner other

renderTypeRefInner :: GqlType -> String
renderTypeRefInner = case _ of
  NamedType { name } -> name
  ListType inner -> "[" <> renderTypeRef inner <> "]"
  NonNullType inner -> renderTypeRefInner inner <> "!"
