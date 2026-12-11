module Prospero.SDL
  ( toSDL
  , federationSDL
  ) where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Data.String.Common (joinWith)
import Data.String as String
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T

toSDL :: forall r. { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType | r } -> String
toSDL schema = do
  let allDecls = Array.nub (allDeclarations schema)
  joinWith "\n\n" allDecls

federationSDL :: forall r. { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType | r } -> String
federationSDL schema = do
  let header = "extend schema @link(url: \"https://specs.apollo.dev/federation/v2.0\", import: [\"@key\"])"
  let allDecls = Array.filter (not <<< isFederationType) (Array.nub (allDeclarations schema))
  joinWith "\n\n" (Array.cons header allDecls)

allDeclarations :: forall r. { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType | r } -> Array String
allDeclarations schema = do
  let queryDecls = collectDeclarations schema.query
  let
    mutationDecls = case schema.mutation of
      Nothing -> []
      Just m -> collectDeclarations m
  let
    subscriptionDecls = case schema.subscription of
      Nothing -> []
      Just s -> collectDeclarations s
  queryDecls <> mutationDecls <> subscriptionDecls

isFederationType :: String -> Boolean
isFederationType =
  startsWith "type _Service"
    || startsWith "type _Entity"
    || startsWith "scalar _Any"
    || startsWith "type _entities"

startsWith :: String -> String -> Boolean
startsWith prefix str = String.take (String.length prefix) str == prefix

collectDeclarations :: GqlType -> Array String
collectDeclarations = case _ of
  NonNullType inner -> collectDeclarations inner
  ListType inner -> collectDeclarations inner
  NamedType reference | T.isReference reference -> []
  NamedType { kind: Object, name, description, fields, keys } -> do
    let fieldDecls = Array.concatMap collectFieldDeclarations fields
    let rendered = renderObjectType name description fields keys
    Array.cons rendered fieldDecls
  NamedType { kind: Interface, name, description, fields } -> do
    let fieldDecls = Array.concatMap collectFieldDeclarations fields
    let rendered = renderInterfaceType name description fields
    Array.cons rendered fieldDecls
  NamedType { kind: InputObject, name, description, fields } -> do
    let fieldDecls = Array.concatMap collectFieldDeclarations fields
    let rendered = renderInputObjectType name description fields
    Array.cons rendered fieldDecls
  NamedType { kind: Enum, name, description, enumValues } ->
    [ renderEnumType name description enumValues ]
  NamedType { kind: Union, name, description, possibleTypes } ->
    [ renderUnionType name description possibleTypes ]
  NamedType { kind: Scalar, name, description }
    | isBuiltinScalar name -> []
    | otherwise -> [ renderCustomScalar name description ]
  NamedType _ -> []

isBuiltinScalar :: String -> Boolean
isBuiltinScalar name = Array.elem name [ "String", "Int", "Float", "Boolean", "ID" ]

collectFieldDeclarations :: T.GqlField -> Array String
collectFieldDeclarations field =
  collectDeclarations field."type"
    <> Array.concatMap (\arg -> collectDeclarations arg."type") field.args

renderDescription :: Maybe String -> String
renderDescription = case _ of
  Nothing -> ""
  Just desc -> "\"\"\"" <> desc <> "\"\"\"\n"

renderObjectType :: String -> Maybe String -> Array T.GqlField -> Array String -> String
renderObjectType name description fields keys = do
  let renderedFields = map renderField fields
  let keyDirectives = map (\k -> " @key(fields: \"" <> k <> "\")") keys
  renderDescription description <> "type " <> name <> joinWith "" keyDirectives <> " {\n" <> joinWith "\n" renderedFields <> "\n}"

renderInterfaceType :: String -> Maybe String -> Array T.GqlField -> String
renderInterfaceType name description fields = do
  let renderedFields = map renderField fields
  renderDescription description <> "interface " <> name <> " {\n" <> joinWith "\n" renderedFields <> "\n}"

renderInputObjectType :: String -> Maybe String -> Array T.GqlField -> String
renderInputObjectType name description fields = do
  let renderedFields = map renderInputField fields
  renderDescription description <> "input " <> name <> " {\n" <> joinWith "\n" renderedFields <> "\n}"

renderEnumType :: String -> Maybe String -> Array String -> String
renderEnumType name description values =
  renderDescription description <> "enum " <> name <> " {\n" <> joinWith "\n" (map (\v -> "  " <> v) values) <> "\n}"

renderUnionType :: String -> Maybe String -> Array String -> String
renderUnionType name description members =
  renderDescription description <> "union " <> name <> " = " <> joinWith " | " members

renderCustomScalar :: String -> Maybe String -> String
renderCustomScalar name description =
  renderDescription description <> "scalar " <> name

renderField :: T.GqlField -> String
renderField field = do
  let args = renderArgs field.args
  let deprecation = renderDeprecation field
  let
    desc = case field.description of
      Nothing -> ""
      Just d -> "  \"\"\"" <> d <> "\"\"\"\n"
  desc <> "  " <> field.name <> args <> ": " <> renderTypeRef field."type" <> deprecation

renderInputField :: T.GqlField -> String
renderInputField field = do
  let
    desc = case field.description of
      Nothing -> ""
      Just d -> "  \"\"\"" <> d <> "\"\"\"\n"
  desc <> "  " <> field.name <> ": " <> renderTypeRef field."type"

renderDeprecation :: T.GqlField -> String
renderDeprecation field
  | not field.isDeprecated = ""
  | otherwise = case field.deprecationReason of
      Nothing -> " @deprecated"
      Just reason -> " @deprecated(reason: \"" <> reason <> "\")"

renderArgs :: Array T.GqlInputValue -> String
renderArgs args
  | Array.null args = ""
  | otherwise = "(" <> joinWith ", " (map renderArg args) <> ")"

renderArg :: T.GqlInputValue -> String
renderArg arg = do
  let base = arg.name <> ": " <> renderTypeRef arg."type"
  case arg.defaultValue of
    Nothing -> base
    Just dv -> base <> " = " <> dv

renderTypeRef :: GqlType -> String
renderTypeRef = case _ of
  NonNullType inner -> renderTypeRefInner inner <> "!"
  other -> renderTypeRefInner other

renderTypeRefInner :: GqlType -> String
renderTypeRefInner = case _ of
  NamedType { name } -> name
  ListType inner -> "[" <> renderTypeRef inner <> "]"
  NonNullType inner -> renderTypeRefInner inner <> "!"
