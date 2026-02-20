module Prospero.Codegen
  ( generateModule
  ) where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..), fromMaybe, maybe)
import Data.String as String
import Data.String.CodeUnits as SCU
import Data.Tuple (Tuple(..))
import Partial.Unsafe (unsafePartial)
import PureScript.CST.Types (Type) as CST
import Tidy.Codegen (binaryOp, binderCtor, dataCtor, declData, declDerive, declInstance, declNewtype, declType, exprIdent, exprString, instValue, printModule, typeApp, typeCtor, typeOp, typeParens, typeRecord, typeRow, typeString, typeWildcard)
import Tidy.Codegen.Monad (codegenModule, importClass, importFrom, importOpen, importType, importTypeOp, importValue, write, writeAndExport)
import Unsafe.Coerce (unsafeCoerce)

-- FFI (returns PureScript-shaped Maybe values via JS conversion)

foreign import introspectSDLImpl :: String -> IntrospectionSchema

-- Introspection types — JS FFI converts nulls to PureScript Maybe

type IntrospectionSchema =
  { types :: Array IType
  , queryType :: Maybe { name :: String }
  , mutationType :: Maybe { name :: String }
  , subscriptionType :: Maybe { name :: String }
  }

type IType =
  { name :: Maybe String
  , kind :: String
  , description :: Maybe String
  , fields :: Maybe (Array IField)
  , enumValues :: Maybe (Array IEnumValue)
  , possibleTypes :: Maybe (Array { name :: String })
  , inputFields :: Maybe (Array IInputValue)
  }

type IEnumValue =
  { name :: String
  , description :: Maybe String
  , isDeprecated :: Boolean
  , deprecationReason :: Maybe String
  }

type IField =
  { name :: String
  , args :: Array IInputValue
  , description :: Maybe String
  , isDeprecated :: Boolean
  , deprecationReason :: Maybe String
  }

type IInputValue =
  { name :: String
  , description :: Maybe String
  , defaultValue :: Maybe String
  }

-- The "type" field uses a recursive structure.
-- We use a foreign data type and accessor functions since PureScript
-- doesn't allow recursive type aliases.

foreign import data TypeRef :: Type

fieldTypeRef :: IField -> TypeRef
fieldTypeRef f = (unsafeCoerce f)."type"

inputValueTypeRef :: IInputValue -> TypeRef
inputValueTypeRef iv = (unsafeCoerce iv)."type"

refName :: TypeRef -> Maybe String
refName r = (unsafeCoerce r).name

refKind :: TypeRef -> String
refKind r = (unsafeCoerce r).kind

refOfType :: TypeRef -> Maybe TypeRef
refOfType r = (unsafeCoerce r).ofType

-- Built-in types to skip

builtinTypes :: Array String
builtinTypes =
  [ "String", "Int", "Float", "Boolean", "ID"
  , "__Schema", "__Type", "__Field", "__InputValue"
  , "__EnumValue", "__Directive", "__DirectiveLocation"
  , "__TypeKind"
  ]

isBuiltin :: String -> Boolean
isBuiltin name = Array.elem name builtinTypes

-- Name conversions

capitalize :: String -> String
capitalize s = case SCU.uncons s of
  Just { head: h, tail } -> String.toUpper (SCU.singleton h) <> tail
  Nothing -> s

-- Type reference conversion

typeRefToType :: forall e. TypeRef -> CST.Type e
typeRefToType ref = unsafePartial case refKind ref of
  "NON_NULL" -> case refOfType ref of
    Just inner -> nonNullType inner
    Nothing -> typeCtor "Unit"
  "LIST" -> case refOfType ref of
    Just inner -> typeApp (typeCtor "Maybe") [ typeApp (typeCtor "Array") [ typeRefToType inner ] ]
    Nothing -> typeApp (typeCtor "Maybe") [ typeApp (typeCtor "Array") [ typeCtor "Unit" ] ]
  _ -> typeApp (typeCtor "Maybe") [ namedType ref ]
  where
  nonNullType inner = unsafePartial case refKind inner of
    "LIST" -> case refOfType inner of
      Just listInner -> typeApp (typeCtor "Array") [ typeRefToType listInner ]
      Nothing -> typeApp (typeCtor "Array") [ typeCtor "Unit" ]
    _ -> namedType inner

  namedType r = unsafePartial case refName r of
    Just "String" -> typeCtor "String"
    Just "Int" -> typeCtor "Int"
    Just "Float" -> typeCtor "Number"
    Just "Boolean" -> typeCtor "Boolean"
    Just "ID" -> typeCtor "ID"
    Just n -> typeCtor n
    Nothing -> typeCtor "Unit"

argsToType :: forall e. Array IInputValue -> CST.Type e
argsToType args = unsafePartial
  if Array.null args then typeCtor "Unit"
  else typeRecord (args <#> argToField) Nothing
  where
  argToField arg = unsafePartial case arg.defaultValue of
    Just value -> Tuple arg.name (typeApp (typeCtor "Defaulted") [ typeString value, nonNullTypeRef (inputValueTypeRef arg) ])
    Nothing -> Tuple arg.name (typeRefToType (inputValueTypeRef arg))

nonNullTypeRef :: forall e. TypeRef -> CST.Type e
nonNullTypeRef ref = unsafePartial case refKind ref of
  "NON_NULL" -> case refOfType ref of
    Just inner -> nonNullTypeRef inner
    Nothing -> typeCtor "Unit"
  "LIST" -> case refOfType ref of
    Just inner -> typeApp (typeCtor "Array") [ typeRefToType inner ]
    Nothing -> typeApp (typeCtor "Array") [ typeCtor "Unit" ]
  _ -> namedTypeRef ref

namedTypeRef :: forall e. TypeRef -> CST.Type e
namedTypeRef r = unsafePartial case refName r of
  Just "String" -> typeCtor "String"
  Just "Int" -> typeCtor "Int"
  Just "Float" -> typeCtor "Number"
  Just "Boolean" -> typeCtor "Boolean"
  Just "ID" -> typeCtor "ID"
  Just n -> typeCtor n
  Nothing -> typeCtor "Unit"

wrapFieldMetadata :: forall e. IField -> CST.Type e -> CST.Type e
wrapFieldMetadata f = wrapMetadata { description: f.description, isDeprecated: f.isDeprecated, deprecationReason: f.deprecationReason }

wrapInputMetadata :: forall e. IInputValue -> CST.Type e -> CST.Type e
wrapInputMetadata iv = wrapMetadata { description: iv.description, isDeprecated: false, deprecationReason: Nothing }

wrapMetadata :: forall e. { description :: Maybe String, isDeprecated :: Boolean, deprecationReason :: Maybe String } -> CST.Type e -> CST.Type e
wrapMetadata meta baseType = unsafePartial do
  let ops = Array.concat
        [ case meta.isDeprecated, meta.deprecationReason of
            true, Just reason -> [ binaryOp "#" (typeApp (typeCtor "Deprecated") [ typeString reason ]) ]
            true, Nothing -> [ binaryOp "#" (typeApp (typeCtor "Deprecated") [ typeString "" ]) ]
            _, _ -> []
        , case meta.description of
            Just desc -> [ binaryOp "#" (typeApp (typeCtor "Described") [ typeString desc ]) ]
            Nothing -> []
        ]
  case Array.null ops of
    true -> baseType
    false -> typeOp baseType ops

-- Main entry point

generateModule :: String -> String -> String
generateModule moduleName sdl = unsafePartial do
  let schema = introspectSDLImpl sdl
  let queryName = schema.queryType <#> _.name
  let mutationName = schema.mutationType <#> _.name
  let subscriptionName = schema.subscriptionType <#> _.name
  let isRootType name = Array.elem (Just name) [ queryName, mutationName, subscriptionName ]
  let userTypes = schema.types # Array.filter \t -> case t.name of
        Just n -> not (isBuiltin n) && not (isRootType n)
        Nothing -> false
  let scalars = userTypes # Array.filter (_.kind >>> eq "SCALAR")
  let enums = userTypes # Array.filter (_.kind >>> eq "ENUM")
  let objects = userTypes # Array.filter (_.kind >>> eq "OBJECT")
  let unions = userTypes # Array.filter (_.kind >>> eq "UNION")
  let inputObjects = userTypes # Array.filter (_.kind >>> eq "INPUT_OBJECT")
  let interfaces = userTypes # Array.filter (_.kind >>> eq "INTERFACE")
  let queryType = schema.types # Array.find \t -> t.name == queryName
  let mutationType = schema.types # Array.find \t -> t.name == mutationName
  let subscriptionType = schema.types # Array.find \t -> t.name == subscriptionName

  printModule $ codegenModule moduleName do
    importOpen "Prelude"
    _ <- importFrom "Data.Maybe" (importType "Maybe")
    _ <- importFrom "Data.Generic.Rep" (importClass "Generic")
    _ <- importFrom "Data.Newtype" (importClass "Newtype")
    _ <- importFrom "Data.Variant" (importType "Variant")
    _ <- importFrom "Prospero.Metadata" (importClass "IsGql")
    _ <- importFrom "Prospero.Metadata" (importType "Object")
    _ <- importFrom "Prospero.Metadata" (importType "Enum")
    _ <- importFrom "Prospero.Metadata" (importType "Union")
    _ <- importFrom "Prospero.Metadata" (importType "Scalar")
    _ <- importFrom "Prospero.Metadata" (importType "InputObject")
    _ <- importFrom "Prospero.Metadata" (importType "Interface")
    _ <- importFrom "Prospero.Scalars" (importType "ID")
    _ <- importFrom "Prospero.InputValue" (importClass "FromInputValue")
    _ <- importFrom "Prospero.Schema" (importValue "genericFromInputValue")
    _ <- importFrom "Prospero.Schema" (importValue "newtypeFromInputValue")
    gqlQuery <- importFrom "Prospero.GqlQuery" (importType "Query")
    gqlMutation <- importFrom "Prospero.GqlQuery" (importType "Mutation")
    gqlSubscription <- importFrom "Prospero.GqlQuery" (importType "Subscription")

    _ <- importFrom "Prospero.Metadata" (importType "Described")
    _ <- importFrom "Prospero.Metadata" (importType "Deprecated")
    _ <- importFrom "Prospero.Metadata" (importType "Defaulted")
    _ <- importFrom "Type.Function" (importTypeOp "#")

    -- Scalars
    traverse_ scalars \t -> case t.name of
      Just name -> do
        writeAndExport $ declNewtype name [] name (typeCtor "String")
        write $ declDerive Nothing [] "Newtype" [ typeCtor name, typeWildcard ]
        write $ declInstance Nothing [] "IsGql" [ typeCtor "Scalar", typeString name, typeCtor name ] []
      Nothing -> pure unit

    -- Enums
    traverse_ enums \t -> case t.name of
      Just name -> do
        let values = fromMaybe [] t.enumValues <#> _.name
        let ctors = values <#> \v -> dataCtor (capitalize (String.toLower v)) []
        writeAndExport $ declData name [] ctors
        write $ declDerive Nothing [] "Generic" [ typeCtor name, typeWildcard ]
        write $ declDerive Nothing [] "Eq" [ typeCtor name ]
        write $ declInstance Nothing [] "Show" [ typeCtor name ]
          (values <#> \v ->
            instValue "show" [ binderCtor (capitalize (String.toLower v)) [] ]
              (exprString v)
          )
        write $ declInstance Nothing [] "FromInputValue" [ typeCtor name ]
          [ instValue "fromInputValue" [] (exprIdent "genericFromInputValue") ]
        write $ declInstance Nothing [] "IsGql" [ typeCtor "Enum", typeString name, typeCtor name ] []
      Nothing -> pure unit

    -- Objects
    traverse_ objects \t -> case t.name of
      Just name -> do
        let fields = fromMaybe [] t.fields
        let recFields = fields <#> \f -> Tuple f.name (wrapFieldMetadata f (typeRefToType (fieldTypeRef f)))
        writeAndExport $ declNewtype name [] name (typeRecord recFields Nothing)
        write $ declDerive Nothing [] "Newtype" [ typeCtor name, typeWildcard ]
        write $ declInstance Nothing [] "IsGql" [ typeCtor "Object", typeString name, typeCtor name ] []
      Nothing -> pure unit

    -- Input Objects
    traverse_ inputObjects \t -> case t.name of
      Just name -> do
        let fields = fromMaybe [] t.inputFields
        let recFields = fields <#> \f -> Tuple f.name (wrapInputMetadata f (typeRefToType (inputValueTypeRef f)))
        writeAndExport $ declNewtype name [] name (typeRecord recFields Nothing)
        write $ declDerive Nothing [] "Newtype" [ typeCtor name, typeWildcard ]
        write $ declInstance Nothing [] "IsGql" [ typeCtor "InputObject", typeString name, typeCtor name ] []
        write $ declInstance Nothing [] "FromInputValue" [ typeCtor name ]
          [ instValue "fromInputValue" [] (exprIdent "newtypeFromInputValue") ]
      Nothing -> pure unit

    -- Interfaces
    traverse_ interfaces \t -> case t.name of
      Just name -> do
        let fields = fromMaybe [] t.fields
        let recFields = fields <#> \f -> Tuple f.name (wrapFieldMetadata f (typeRefToType (fieldTypeRef f)))
        writeAndExport $ declNewtype name [] name (typeRecord recFields Nothing)
        write $ declDerive Nothing [] "Newtype" [ typeCtor name, typeWildcard ]
        write $ declInstance Nothing [] "IsGql" [ typeCtor "Interface", typeString name, typeCtor name ] []
      Nothing -> pure unit

    -- Unions
    traverse_ unions \t -> case t.name of
      Just name -> do
        let members = fromMaybe [] t.possibleTypes <#> _.name
        let variantRow = typeRow (members <#> \m -> Tuple m (typeCtor m)) Nothing
        writeAndExport $ declNewtype name [] name (typeParens (typeApp (typeCtor "Variant") [ variantRow ]))
        write $ declDerive Nothing [] "Newtype" [ typeCtor name, typeWildcard ]
        write $ declInstance Nothing [] "IsGql" [ typeCtor "Union", typeString name, typeCtor name ] []
      Nothing -> pure unit

    -- Schema type
    let schemaFields = Array.concat
          [ maybe [] (rootFields gqlQuery true) queryType
          , maybe [] (rootFields gqlMutation true) mutationType
          , maybe [] (rootFields gqlSubscription false) subscriptionType
          ]
    writeAndExport $ declType "Schema" [] (typeRecord schemaFields Nothing)

  where
  traverse_ xs f = Array.foldl (\acc x -> acc *> f x) (pure unit) xs

  rootFields wrapper hasArgs t =
    let fields = fromMaybe [] t.fields
    in fields <#> \f -> unsafePartial do
      let resultType = typeRefToType (fieldTypeRef f)
      let wrappedType =
            if hasArgs then do
              let argType = argsToType f.args
              typeApp (typeCtor wrapper) [ argType, resultType ]
            else
              typeApp (typeCtor wrapper) [ resultType ]
      Tuple f.name (wrapFieldMetadata f wrappedType)
