import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Either from "../Data.Either/index.js";
import * as Data_Eq from "../Data.Eq/index.js";
import * as Data_Foldable from "../Data.Foldable/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_Generic_Rep from "../Data.Generic.Rep/index.js";
import * as Data_Identity from "../Data.Identity/index.js";
import * as Data_Map_Internal from "../Data.Map.Internal/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Ord from "../Data.Ord/index.js";
import * as Data_Semigroup from "../Data.Semigroup/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_String_CodePoints from "../Data.String.CodePoints/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Data_Tuple from "../Data.Tuple/index.js";
import * as Data_Unit from "../Data.Unit/index.js";
import * as Effect from "../Effect/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Ref from "../Effect.Ref/index.js";
import * as Foreign_Object from "../Foreign.Object/index.js";
import * as Prospero_CacheControl from "../Prospero.CacheControl/index.js";
import * as Prospero_Client from "../Prospero.Client/index.js";
import * as Prospero_Crypto from "../Prospero.Crypto/index.js";
import * as Prospero_DataLoader from "../Prospero.DataLoader/index.js";
import * as Prospero_Defer from "../Prospero.Defer/index.js";
import * as Prospero_Directive from "../Prospero.Directive/index.js";
import * as Prospero_Execution from "../Prospero.Execution/index.js";
import * as Prospero_Fastify from "../Prospero.Fastify/index.js";
import * as Prospero_GraphQLError from "../Prospero.GraphQLError/index.js";
import * as Prospero_GraphQLWS from "../Prospero.GraphQLWS/index.js";
import * as Prospero_Http from "../Prospero.Http/index.js";
import * as Prospero_InputValue from "../Prospero.InputValue/index.js";
import * as Prospero_Metadata from "../Prospero.Metadata/index.js";
import * as Prospero_Parser from "../Prospero.Parser/index.js";
import * as Prospero_Parser_AST from "../Prospero.Parser.AST/index.js";
import * as Prospero_PersistedQueries from "../Prospero.PersistedQueries/index.js";
import * as Prospero_Relay from "../Prospero.Relay/index.js";
import * as Prospero_ResponseValue from "../Prospero.ResponseValue/index.js";
import * as Prospero_RootResolver from "../Prospero.RootResolver/index.js";
import * as Prospero_SDL from "../Prospero.SDL/index.js";
import * as Prospero_Scalars from "../Prospero.Scalars/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Prospero_SchemaTransform from "../Prospero.SchemaTransform/index.js";
import * as Prospero_Step from "../Prospero.Step/index.js";
import * as Prospero_Subscription from "../Prospero.Subscription/index.js";
import * as Prospero_Tracing from "../Prospero.Tracing/index.js";
import * as Prospero_Types from "../Prospero.Types/index.js";
import * as Prospero_Upload from "../Prospero.Upload/index.js";
import * as Prospero_Validation from "../Prospero.Validation/index.js";
import * as Prospero_Wrapper from "../Prospero.Wrapper/index.js";
import * as Test_MockWS from "../Test.MockWS/index.js";
import * as Test_Server from "../Test.Server/index.js";
import * as Test_Spec from "../Test.Spec/index.js";
import * as Test_Spec_Assertions from "../Test.Spec.Assertions/index.js";
import * as Test_Spec_Reporter_Console from "../Test.Spec.Reporter.Console/index.js";
import * as Test_Spec_Runner from "../Test.Spec.Runner/index.js";
import * as Yoga_Fastify_Fastify from "../Yoga.Fastify.Fastify/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
var NewHopeIsSymbol = {
    reflectSymbol: function () {
        return "NewHope";
    }
};
var EmpireIsSymbol = {
    reflectSymbol: function () {
        return "Empire";
    }
};
var JediIsSymbol = {
    reflectSymbol: function () {
        return "Jedi";
    }
};
var gqlEnumResolveSum = /* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(NewHopeIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(EmpireIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(JediIsSymbol)));
var emailIsSymbol = {
    reflectSymbol: function () {
        return "email";
    }
};
var nameIsSymbol = {
    reflectSymbol: function () {
        return "name";
    }
};
var fromInputRecordCons = /* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()();
var gqlSchemaRecordGqlNonNull = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordGqlNonNull();
var gqlSchemaRecordFunction = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordFunction();
var fileIsSymbol = {
    reflectSymbol: function () {
        return "file";
    }
};
var gqlSchema = /* #__PURE__ */ Prospero_Schema.gqlSchema();
var UploadIsSymbol = {
    reflectSymbol: function () {
        return "Upload";
    }
};
var gqlSchemaArgsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(fileIsSymbol)(Prospero_Upload.fromInputValueUpload)(/* #__PURE__ */ gqlSchema(UploadIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindScalarGqlN(UploadIsSymbol)()))(Prospero_Schema.gqlSchemaArgsNil);
var gqlSchemaOm = /* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaStringGqlNonNull);
var gqlFieldArgsRecordFunctio = /* #__PURE__ */ Prospero_Schema.gqlFieldArgsRecordFunctio();
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var CharacterIsSymbol = {
    reflectSymbol: function () {
        return "Character";
    }
};
var ageIsSymbol = {
    reflectSymbol: function () {
        return "age";
    }
};
var gqlSchemaFieldsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(nameIsSymbol)(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded);
var gqlSchemaFieldsCons1 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(ageIsSymbol)(Prospero_Schema.gqlSchemaIntGqlNonNullGql)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ gqlSchemaFieldsCons(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()();
var gqlSchema1 = /* #__PURE__ */ gqlSchema(CharacterIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(CharacterIsSymbol)()()(gqlSchemaFieldsCons1));
var gqlSchemaFieldsCons2 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "displayName";
    }
});
var gqlSchemaFieldsCons3 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "users";
    }
});
var RelayUserIsSymbol = {
    reflectSymbol: function () {
        return "RelayUser";
    }
};
var ProfileIsSymbol = {
    reflectSymbol: function () {
        return "Profile";
    }
};
var gqlSchemaDeprecated = /* #__PURE__ */ Prospero_Schema.gqlSchemaDeprecated(Prospero_Schema.gqlSchemaStringGqlNonNull);
var hasGqlCostDeprecated = /* #__PURE__ */ Prospero_Metadata.hasGqlCostDeprecated(Prospero_Metadata.hasGqlCost);
var hasGqlCacheControlDepreca = /* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlDepreca(Prospero_Metadata.hasGqlCacheControl);
var hasGqlNameDeprecated = /* #__PURE__ */ Prospero_Metadata.hasGqlNameDeprecated(Prospero_Metadata.hasGqlName);
var readForeignRecord = /* #__PURE__ */ Yoga_JSON.readForeignRecord();
var readJSON_ = /* #__PURE__ */ Yoga_JSON.readJSON_(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "type";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()()));
var mapFlipped = /* #__PURE__ */ Data_Functor.mapFlipped(Data_Maybe.functorMaybe);
var NodeIsSymbol = {
    reflectSymbol: function () {
        return "Node";
    }
};
var gqlSchemaFieldsCons4 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "id";
    }
});
var gqlSchema2 = /* #__PURE__ */ gqlSchema(NodeIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindInterfaceG(NodeIsSymbol)()()(/* #__PURE__ */ gqlSchemaFieldsCons4(Prospero_Schema.gqlSchemaIDGqlNonNullGqlI)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "label";
    }
})(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()));
var inputIsSymbol = {
    reflectSymbol: function () {
        return "input";
    }
};
var CreateUserInputIsSymbol = {
    reflectSymbol: function () {
        return "CreateUserInput";
    }
};
var gqlSchemaArgsCons1 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil);
var gqlSchemaOm1 = /* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaIDGqlNonNullGqlI);
var fromFoldable = /* #__PURE__ */ Data_Map_Internal.fromFoldable(Data_Ord.ordString)(Data_Foldable.foldableArray);
var lookup = /* #__PURE__ */ Data_Map_Internal.lookup(Data_Ord.ordString);
var ProductIsSymbol = {
    reflectSymbol: function () {
        return "Product";
    }
};
var gqlSchema3 = /* #__PURE__ */ gqlSchema(ProductIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(ProductIsSymbol)()()(/* #__PURE__ */ gqlSchemaFieldsCons(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "price";
    }
})(Prospero_Schema.gqlSchemaIntGqlNonNullGql)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "upc";
    }
})(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()()));
var resolve = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchema3);
var EpisodeIsSymbol = {
    reflectSymbol: function () {
        return "Episode";
    }
};
var DateTimeIsSymbol = {
    reflectSymbol: function () {
        return "DateTime";
    }
};
var CostUserIsSymbol = {
    reflectSymbol: function () {
        return "CostUser";
    }
};
var gqlSchemaFieldsCons5 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "posts";
    }
});
var CostPostIsSymbol = {
    reflectSymbol: function () {
        return "CostPost";
    }
};
var gqlSchemaFieldsCons6 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "title";
    }
})(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()();
var CachedPostIsSymbol = {
    reflectSymbol: function () {
        return "CachedPost";
    }
};
var SearchResultIsSymbol = {
    reflectSymbol: function () {
        return "SearchResult";
    }
};
var gqlSchemaFieldsCons7 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "character";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(fromInputRecordCons)(gqlSchemaArgsCons1)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaybeGqlNullable(gqlSchema1)()))())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons1))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded);
var charactersIsSymbol = {
    reflectSymbol: function () {
        return "characters";
    }
};
var gqlSchemaFieldsCons8 = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(charactersIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchema1)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded);
var gqlSchemaRecordGqlNonNull1 = /* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ gqlSchemaFieldsCons7(/* #__PURE__ */ gqlSchemaFieldsCons8(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()());
var MessageIsSymbol = {
    reflectSymbol: function () {
        return "Message";
    }
};
var mkSchemaWithSubscriptions = /* #__PURE__ */ Prospero_RootResolver.mkSchemaWithSubscriptions(gqlSchemaRecordGqlNonNull1)(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "newMessage";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaEventSource(/* #__PURE__ */ gqlSchema(MessageIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(MessageIsSymbol)()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "from";
    }
})(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "text";
    }
})(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()))))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()));
var mkSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull1);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit);
var helloIsSymbol = {
    reflectSymbol: function () {
        return "hello";
    }
};
var mkSchema1 = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ gqlSchemaFieldsCons7(/* #__PURE__ */ gqlSchemaFieldsCons8(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(helloIsSymbol)(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()()));
var pure1 = /* #__PURE__ */ Control_Applicative.pure(Effect.applicativeEffect);
var describe = /* #__PURE__ */ Test_Spec.describe(Data_Identity.monadIdentity);
var discard2 = /* #__PURE__ */ discard(/* #__PURE__ */ Test_Spec.bindSpecT(Data_Identity.bindIdentity));
var it = /* #__PURE__ */ Test_Spec.it(Data_Identity.monadIdentity)(Test_Spec.exampleMUnit);
var bind = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var shouldEqual = /* #__PURE__ */ Test_Spec_Assertions.shouldEqual(Effect_Aff.monadThrowAff);
var shouldEqual1 = /* #__PURE__ */ shouldEqual(Prospero_ResponseValue.showResponseValue)(Prospero_ResponseValue.eqResponseValue);
var fromHomogeneous = /* #__PURE__ */ Foreign_Object.fromHomogeneous();
var shouldEqual2 = /* #__PURE__ */ shouldEqual(Data_Show.showString)(Data_Eq.eqString);
var showEither = /* #__PURE__ */ Data_Either.showEither(Data_Show.showString);
var showArray = /* #__PURE__ */ Data_Show.showArray(Prospero_Execution.showSelection);
var eqEither = /* #__PURE__ */ Data_Either.eqEither(Data_Eq.eqString);
var eqArray = /* #__PURE__ */ Data_Eq.eqArray(Prospero_Execution.eqSelection);
var shouldEqual3 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ showEither(showArray))(/* #__PURE__ */ eqEither(eqArray));
var fail = /* #__PURE__ */ Test_Spec_Assertions.fail(Effect_Aff.monadThrowAff);
var showRecord = /* #__PURE__ */ Data_Show.showRecord()();
var operationTypeIsSymbol = {
    reflectSymbol: function () {
        return "operationType";
    }
};
var selectionsIsSymbol = {
    reflectSymbol: function () {
        return "selections";
    }
};
var eqRec = /* #__PURE__ */ Data_Eq.eqRec();
var eqRowCons = /* #__PURE__ */ Data_Eq.eqRowCons(Data_Eq.eqRowNil)();
var shouldEqual4 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ showEither(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(operationTypeIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(selectionsIsSymbol)(showArray))(Prospero_Parser_AST.showOperationType))))(/* #__PURE__ */ eqEither(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(selectionsIsSymbol)(eqArray))()(operationTypeIsSymbol)(Prospero_Parser_AST.eqOperationType))));
var shouldEqual5 = /* #__PURE__ */ shouldEqual(Prospero_Parser_AST.showOperationType)(Prospero_Parser_AST.eqOperationType);
var gqlSchemaRecordGqlNonNull2 = /* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "greet";
    }
})(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()());
var mkSchemaWithMutations = /* #__PURE__ */ Prospero_RootResolver.mkSchemaWithMutations(gqlSchemaRecordGqlNonNull1)(gqlSchemaRecordGqlNonNull2);
var discard3 = /* #__PURE__ */ discard(Effect_Aff.bindAff);
var shouldEqual6 = /* #__PURE__ */ shouldEqual(Data_Show.showBoolean)(Data_Eq.eqBoolean);
var elem = /* #__PURE__ */ Data_Array.elem(Data_Eq.eqString);
var mkSchema2 = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ gqlSchemaFieldsCons4(gqlSchemaOm1)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()));
var fromInputValue = /* #__PURE__ */ Prospero_InputValue.fromInputValue(Prospero_Scalars.fromInputValueID);
var shouldEqual7 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(Prospero_Scalars.showID))(/* #__PURE__ */ Data_Maybe.eqMaybe(Prospero_Scalars.eqID));
var resolve1 = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchema2);
var showArray1 = /* #__PURE__ */ Data_Show.showArray(Prospero_GraphQLError.showPathSegment);
var eqArray1 = /* #__PURE__ */ Data_Eq.eqArray(Prospero_GraphQLError.eqPathSegment);
var shouldEqual8 = /* #__PURE__ */ shouldEqual(showArray1)(eqArray1);
var columnIsSymbol = {
    reflectSymbol: function () {
        return "column";
    }
};
var lineIsSymbol = {
    reflectSymbol: function () {
        return "line";
    }
};
var showArray2 = /* #__PURE__ */ Data_Show.showArray(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(columnIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(lineIsSymbol)(Data_Show.showInt))(Data_Show.showInt)));
var eqArray2 = /* #__PURE__ */ Data_Eq.eqArray(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(lineIsSymbol)(Data_Eq.eqInt))()(columnIsSymbol)(Data_Eq.eqInt)));
var shouldEqual9 = /* #__PURE__ */ shouldEqual(showArray2)(eqArray2);
var extensionsIsSymbol = {
    reflectSymbol: function () {
        return "extensions";
    }
};
var locationsIsSymbol = {
    reflectSymbol: function () {
        return "locations";
    }
};
var messageIsSymbol = {
    reflectSymbol: function () {
        return "message";
    }
};
var pathIsSymbol = {
    reflectSymbol: function () {
        return "path";
    }
};
var shouldEqual10 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(extensionsIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsCons(locationsIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsCons(messageIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(pathIsSymbol)(showArray1))(Data_Show.showString))(showArray2))(/* #__PURE__ */ Foreign_Object.showObject(Prospero_ResponseValue.showResponseValue)))))(/* #__PURE__ */ Data_Eq.eqArray(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(pathIsSymbol)(eqArray1))()(messageIsSymbol)(Data_Eq.eqString))()(locationsIsSymbol)(eqArray2))()(extensionsIsSymbol)(/* #__PURE__ */ Foreign_Object.eqObject(Prospero_ResponseValue.eqResponseValue)))));
var shouldEqual11 = /* #__PURE__ */ shouldEqual(Data_Show.showInt)(Data_Eq.eqInt);
var map = /* #__PURE__ */ Data_Functor.map(Data_Functor.functorArray);
var showMaybe = /* #__PURE__ */ Data_Maybe.showMaybe(Data_Show.showString);
var eqMaybe = /* #__PURE__ */ Data_Maybe.eqMaybe(Data_Eq.eqString);
var shouldEqual12 = /* #__PURE__ */ shouldEqual(showMaybe)(eqMaybe);
var shouldEqual13 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(/* #__PURE__ */ Data_Map_Internal.showMap(Data_Show.showString)(Prospero_InputValue.showInputValue)))(/* #__PURE__ */ Data_Maybe.eqMaybe(/* #__PURE__ */ Data_Map_Internal.eqMap(Data_Eq.eqString)(Prospero_InputValue.eqInputValue)));
var pure2 = /* #__PURE__ */ Control_Applicative.pure(Effect_Aff.applicativeAff);
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var mkDataLoader = /* #__PURE__ */ Prospero_DataLoader.mkDataLoader(Data_Ord.ordString);
var load = /* #__PURE__ */ Prospero_DataLoader.load(Data_Ord.ordString);
var shouldEqual14 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(Data_Show.showString))(/* #__PURE__ */ Data_Eq.eqArray(Data_Eq.eqString));
var append1 = /* #__PURE__ */ Data_Semigroup.append(Data_Semigroup.semigroupArray);
var shouldEqual15 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(Prospero_ResponseValue.showResponseValue))(/* #__PURE__ */ Data_Maybe.eqMaybe(Prospero_ResponseValue.eqResponseValue));
var shouldEqual16 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(showMaybe))(/* #__PURE__ */ Data_Eq.eqArray(eqMaybe));
var withMutations = /* #__PURE__ */ Prospero_RootResolver.withMutations(gqlSchemaRecordGqlNonNull2);
var shouldEqual17 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(Data_Show.showInt))(/* #__PURE__ */ Data_Maybe.eqMaybe(Data_Eq.eqInt));
var bind1 = /* #__PURE__ */ Control_Bind.bind(Yoga_Om.bindOm);
var select = /* #__PURE__ */ Prospero_Client.select()()()()();
var select1 = /* #__PURE__ */ select({
    reflectSymbol: function () {
        return "name age";
    }
});
var select2 = /* #__PURE__ */ select(nameIsSymbol);
var select3 = /* #__PURE__ */ select({
    reflectSymbol: function () {
        return "name, age";
    }
});
var select4 = /* #__PURE__ */ select({
    reflectSymbol: function () {
        return "  name ,  age  ";
    }
});
var select5 = /* #__PURE__ */ select({
    reflectSymbol: function () {
        return "members { name age }";
    }
});
var select6 = /* #__PURE__ */ select({
    reflectSymbol: function () {
        return "name members { name }";
    }
});
var withArgs = /* #__PURE__ */ Prospero_Client.withArgs(/* #__PURE__ */ Yoga_JSON.writeForeignRecord()(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons(nameIsSymbol)(Yoga_JSON.writeForeignString)(Yoga_JSON.writeForeignFieldsNilRowR)()()()));
var query = /* #__PURE__ */ Prospero_Client.query()()()();
var query1 = /* #__PURE__ */ query({
    reflectSymbol: function () {
        return "characters { name age }";
    }
});
var query2 = /* #__PURE__ */ query({
    reflectSymbol: function () {
        return "character { name }";
    }
});
var query3 = /* #__PURE__ */ query(helloIsSymbol);
var listen = /* #__PURE__ */ Yoga_Fastify_Fastify.listen();
var readForeignFieldsCons = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "data";
    }
});
var runSelection = /* #__PURE__ */ Prospero_Client.runSelection(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(helloIsSymbol)(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()()))(Yoga_JSON.readForeignFieldsNilRowRo)()()));
var runSelection1 = /* #__PURE__ */ Prospero_Client.runSelection(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(charactersIsSymbol)(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(ageIsSymbol)(Yoga_JSON.readForeignInt)(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(nameIsSymbol)(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())()())))(Yoga_JSON.readForeignFieldsNilRowRo)()()))(Yoga_JSON.readForeignFieldsNilRowRo)()()));
var shouldEqual18 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(ageIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(nameIsSymbol)(Data_Show.showString))(Data_Show.showInt))))(/* #__PURE__ */ Data_Eq.eqArray(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(nameIsSymbol)(Data_Eq.eqString))()(ageIsSymbol)(Data_Eq.eqInt))));

// Relay test types
var RelayUser = function (x) {
    return x;
};
var Profile = function (x) {
    return x;
};

// Federation test types
var Product = function (x) {
    return x;
};
var Node = function (x) {
    return x;
};

// Subscription test types
var Message = function (x) {
    return x;
};
var NewHope = /* #__PURE__ */ (function () {
    function NewHope() {

    };
    NewHope.value = new NewHope();
    return NewHope;
})();
var Empire = /* #__PURE__ */ (function () {
    function Empire() {

    };
    Empire.value = new Empire();
    return Empire;
})();
var Jedi = /* #__PURE__ */ (function () {
    function Jedi() {

    };
    Jedi.value = new Jedi();
    return Jedi;
})();
var DateTime = function (x) {
    return x;
};

// Input object test types
var CreateUserInput = function (x) {
    return x;
};

// Input object test types
// Cost test types
var CostPost = function (x) {
    return x;
};
var CostUser = function (x) {
    return x;
};
var Character = function (x) {
    return x;
};
var AsHuman = /* #__PURE__ */ (function () {
    function AsHuman(value0) {
        this.value0 = value0;
    };
    AsHuman.create = function (value0) {
        return new AsHuman(value0);
    };
    return AsHuman;
})();
var AsDroid = /* #__PURE__ */ (function () {
    function AsDroid(value0) {
        this.value0 = value0;
    };
    AsDroid.create = function (value0) {
        return new AsDroid(value0);
    };
    return AsDroid;
})();

// Test types for new features
var Team = function (x) {
    return x;
};

// Cache control test types
var CachedPost = function (x) {
    return x;
};
var showEpisode = {
    show: function (v) {
        if (v instanceof NewHope) {
            return "NewHope";
        };
        if (v instanceof Empire) {
            return "Empire";
        };
        if (v instanceof Jedi) {
            return "Jedi";
        };
        throw new Error("Failed pattern match at Test.Main (line 79, column 1 - line 82, column 21): " + [ v.constructor.name ]);
    }
};
var newtypeTeam_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeRelayUser_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeProfile_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeProduct_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeNode_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeMessage_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeDateTime_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeCreateUserInput_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeCostUser_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeCostPost_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeCharacter_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeCachedPost_ = {
    Coercible0: function () {
        return undefined;
    }
};
var isGqlUnion$34SearchResult$34S = {};
var isGqlScalar$34DateTime$34Date = {};
var isGqlObject$34Team$34Team = {};
var isGqlObject$34RelayUser$34Rel = {};
var isGqlObject$34Profile$34Profi = {};
var isGqlObject$34Product$34Produ = {};
var isGqlObject$34Message$34Messa = {};
var isGqlObject$34CostUser$34Cost = {};
var isGqlObject$34CostPost$34Cost = {};
var isGqlObject$34Character$34Cha = {};
var isGqlObject$34CachedPost$34Ca = {};
var isGqlInterface$34Node$34Node = {};
var isGqlInputObject$34CreateUs = {};
var isGqlEnum$34Episode$34Episode = {};
var genericSearchResult_ = {
    to: function (x) {
        if (x instanceof Data_Generic_Rep.Inl) {
            return new AsHuman(x.value0);
        };
        if (x instanceof Data_Generic_Rep.Inr) {
            return new AsDroid(x.value0);
        };
        throw new Error("Failed pattern match at Test.Main (line 91, column 1 - line 91, column 39): " + [ x.constructor.name ]);
    },
    from: function (x) {
        if (x instanceof AsHuman) {
            return new Data_Generic_Rep.Inl(x.value0);
        };
        if (x instanceof AsDroid) {
            return new Data_Generic_Rep.Inr(x.value0);
        };
        throw new Error("Failed pattern match at Test.Main (line 91, column 1 - line 91, column 39): " + [ x.constructor.name ]);
    }
};
var gqlSchema4 = /* #__PURE__ */ gqlSchema(SearchResultIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindUnionGqlNo(SearchResultIsSymbol)(genericSearchResult_)(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersSum(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersConstructo({
    reflectSymbol: function () {
        return "AsHuman";
    }
})(gqlSchema1))(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersConstructo({
    reflectSymbol: function () {
        return "AsDroid";
    }
})(gqlSchema1))));
var resolve2 = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchema4);
var genericEpisode_ = {
    to: function (x) {
        if (x instanceof Data_Generic_Rep.Inl) {
            return NewHope.value;
        };
        if (x instanceof Data_Generic_Rep.Inr && x.value0 instanceof Data_Generic_Rep.Inl) {
            return Empire.value;
        };
        if (x instanceof Data_Generic_Rep.Inr && x.value0 instanceof Data_Generic_Rep.Inr) {
            return Jedi.value;
        };
        throw new Error("Failed pattern match at Test.Main (line 76, column 1 - line 76, column 34): " + [ x.constructor.name ]);
    },
    from: function (x) {
        if (x instanceof NewHope) {
            return new Data_Generic_Rep.Inl(Data_Generic_Rep.NoArguments.value);
        };
        if (x instanceof Empire) {
            return new Data_Generic_Rep.Inr(new Data_Generic_Rep.Inl(Data_Generic_Rep.NoArguments.value));
        };
        if (x instanceof Jedi) {
            return new Data_Generic_Rep.Inr(new Data_Generic_Rep.Inr(Data_Generic_Rep.NoArguments.value));
        };
        throw new Error("Failed pattern match at Test.Main (line 76, column 1 - line 76, column 34): " + [ x.constructor.name ]);
    }
};
var gqlSchema5 = /* #__PURE__ */ gqlSchema(EpisodeIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindEnumGqlNon(EpisodeIsSymbol)(genericEpisode_)(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(NewHopeIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(EmpireIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(JediIsSymbol))))(gqlEnumResolveSum));
var resolve3 = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchema5);
var fromInputValueEpisode = {
    fromInputValue: /* #__PURE__ */ Prospero_Schema.genericFromInputValue(genericEpisode_)(gqlEnumResolveSum)
};
var fromInputValue1 = /* #__PURE__ */ Prospero_InputValue.fromInputValue(fromInputValueEpisode);
var fromInputValueCreateUserI = {
    fromInputValue: /* #__PURE__ */ Prospero_InputValue.newtypeFromInputValue()()(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(emailIsSymbol)(Prospero_InputValue.fromInputValueString)(fromInputRecordCons)()())
};
var gqlSchemaArgsCons2 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(inputIsSymbol)(fromInputValueCreateUserI)(/* #__PURE__ */ gqlSchema(CreateUserInputIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindInputObjec(CreateUserInputIsSymbol)()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(emailIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(gqlSchemaArgsCons1))))(Prospero_Schema.gqlSchemaArgsNil);
var eqEpisode = {
    eq: function (x) {
        return function (y) {
            if (x instanceof NewHope && y instanceof NewHope) {
                return true;
            };
            if (x instanceof Empire && y instanceof Empire) {
                return true;
            };
            if (x instanceof Jedi && y instanceof Jedi) {
                return true;
            };
            return false;
        };
    }
};
var shouldEqual19 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(showEpisode))(/* #__PURE__ */ Data_Maybe.eqMaybe(eqEpisode));

// Custom directive test types
var uppercaseDirective = /* #__PURE__ */ (function () {
    return {
        name: "uppercase",
        description: new Data_Maybe.Just("Uppercases the result of a field"),
        locations: [ Prospero_Directive.FIELD.value ],
        args: [  ],
        apply: function (v) {
            return function (action) {
                return action;
            };
        }
    };
})();
var uploadSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "uploadFile";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(fileIsSymbol)(Prospero_Upload.fromInputValueUpload)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons)(gqlSchemaOm)())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    uploadFile: function (v) {
        return pure("Uploaded: " + v.file);
    }
});
var testResolve = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchema1);
var runTestOm = Prospero_Fastify.runSimple;
var runTestAff = Prospero_Fastify.runSimple;
var renamedSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ gqlSchemaFieldsCons2(/* #__PURE__ */ Prospero_Schema.gqlSchemaNamed(gqlSchemaOm))()(Prospero_Schema.gqlFieldArgs)(/* #__PURE__ */ Prospero_Metadata.hasGqlDescriptionNamed(Prospero_Metadata.hasGqlDescription))(/* #__PURE__ */ Prospero_Metadata.hasGqlDeprecatedNamed(Prospero_Metadata.hasGqlDeprecated))(/* #__PURE__ */ Prospero_Metadata.hasGqlCostNamed(Prospero_Metadata.hasGqlCost))(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlNamed(Prospero_Metadata.hasGqlCacheControl))(/* #__PURE__ */ Prospero_Metadata.hasGqlNameNamed({
    reflectSymbol: function () {
        return "display_name";
    }
}))(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    displayName: /* #__PURE__ */ Prospero_Metadata.named(/* #__PURE__ */ pure("Alice"))
});
var relaySchema = /* #__PURE__ */ (function () {
    return Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull(gqlSchemaFieldsCons3(Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaConnectionGqlNon(gqlSchema(RelayUserIsSymbol)(Prospero_Schema.gqlSchemaByKindObjectGqlN(RelayUserIsSymbol)()()(gqlSchemaFieldsCons1)))))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
        users: pure(Prospero_Relay.connectionFromArray([ {
            name: "Alice",
            age: 30
        }, {
            name: "Bob",
            age: 25
        } ])({
            first: new Data_Maybe.Just(2),
            after: Data_Maybe.Nothing.value,
            last: Data_Maybe.Nothing.value,
            before: Data_Maybe.Nothing.value
        }))
    });
})();
var profileSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "profile";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ gqlSchema(ProfileIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(ProfileIsSymbol)()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "bio";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaDescribed(gqlSchemaDeprecated))()(Prospero_Schema.gqlFieldArgs)(/* #__PURE__ */ Prospero_Metadata.hasGqlDescriptionDescribe({
    reflectSymbol: function () {
        return "A short biography";
    }
}))(Prospero_Metadata.hasGqlDeprecated)(/* #__PURE__ */ Prospero_Metadata.hasGqlCostDescribed(hasGqlCostDeprecated))(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlDescrib(hasGqlCacheControlDepreca))(/* #__PURE__ */ Prospero_Metadata.hasGqlNameDescribed(hasGqlNameDeprecated))(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ gqlSchemaFieldsCons2(/* #__PURE__ */ Prospero_Schema.gqlSchemaDescribed(Prospero_Schema.gqlSchemaStringGqlNonNull))()(Prospero_Schema.gqlFieldArgs)(/* #__PURE__ */ Prospero_Metadata.hasGqlDescriptionDescribe({
    reflectSymbol: function () {
        return "The user's display name";
    }
}))(Prospero_Metadata.hasGqlDeprecated)(/* #__PURE__ */ Prospero_Metadata.hasGqlCostDescribed(Prospero_Metadata.hasGqlCost))(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlDescrib(Prospero_Metadata.hasGqlCacheControl))(/* #__PURE__ */ Prospero_Metadata.hasGqlNameDescribed(Prospero_Metadata.hasGqlName))(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "oldField";
    }
})(gqlSchemaDeprecated)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(/* #__PURE__ */ Prospero_Metadata.hasGqlDeprecatedDeprecate({
    reflectSymbol: function () {
        return "Use displayName instead";
    }
}))(hasGqlCostDeprecated)(hasGqlCacheControlDepreca)(hasGqlNameDeprecated)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()()))))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    profile: /* #__PURE__ */ pure({
        displayName: /* #__PURE__ */ Prospero_Metadata.described("Alice"),
        oldField: /* #__PURE__ */ Prospero_Metadata.deprecated("legacy"),
        bio: /* #__PURE__ */ Prospero_Metadata.described(/* #__PURE__ */ Prospero_Metadata.deprecated("old bio"))
    })
});
var parseType = function (str) {
    var rv = readJSON_(str);
    return mapFlipped(rv)(function (v) {
        return v.type;
    });
};
var nodeSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "node";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(gqlSchema2))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    node: /* #__PURE__ */ pure({
        id: "1",
        label: "x"
    })
});

// Zero-boilerplate: no newtype, no IsGql, no derive
var namedRecordSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "author";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaName({
    reflectSymbol: function () {
        return "Author";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(gqlSchemaFieldsCons1))))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    author: /* #__PURE__ */ Prospero_Metadata.nameType(/* #__PURE__ */ pure({
        name: "Bob",
        age: 42
    }))
});
var inputObjectSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "createUser";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(inputIsSymbol)(fromInputValueCreateUserI)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons2)(gqlSchemaOm)())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons2))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    createUser: function (v) {
        return pure("Created: " + v.input.name);
    }
});
var idSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "userId";
    }
})(gqlSchemaOm1)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    userId: /* #__PURE__ */ pure("x")
});
var federatedSchema = /* #__PURE__ */ (function () {
    var entityResolvers = fromFoldable([ new Data_Tuple.Tuple("Product", {
        keys: [ "upc" ],
        resolver: function (rep) {
            var v = lookup("upc")(rep);
            if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_InputValue.InputString) {
                return resolve({
                    upc: v.value0.value0,
                    name: "Widget",
                    price: 100
                });
            };
            return new Prospero_Step.PureStep(Prospero_ResponseValue.NullValue.value);
        }
    }) ]);
    return Prospero_RootResolver.withFederation(entityResolvers)(Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull(Prospero_Schema.gqlSchemaFieldsCons({
        reflectSymbol: function () {
            return "product";
        }
    })(Prospero_Schema.gqlSchemaOm(gqlSchema3))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
        product: pure({
            upc: "abc",
            name: "Widget",
            price: 100
        })
    }));
})();
var extractTypeNames = /* #__PURE__ */ (function () {
    var extractName = function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = Foreign_Object.lookup("name")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.StringValue) {
                return new Data_Maybe.Just(v1.value0.value0);
            };
            return Data_Maybe.Nothing.value;
        };
        return Data_Maybe.Nothing.value;
    };
    return function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = Foreign_Object.lookup("__schema")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                var v2 = Foreign_Object.lookup("types")(v1.value0.value0);
                if (v2 instanceof Data_Maybe.Just && v2.value0 instanceof Prospero_ResponseValue.ListValue) {
                    return Data_Array.mapMaybe(extractName)(v2.value0.value0);
                };
                return [  ];
            };
            return [  ];
        };
        return [  ];
    };
})();
var extractDirectiveNames = /* #__PURE__ */ (function () {
    var extractName = function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = Foreign_Object.lookup("name")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.StringValue) {
                return new Data_Maybe.Just(v1.value0.value0);
            };
            return Data_Maybe.Nothing.value;
        };
        return Data_Maybe.Nothing.value;
    };
    return function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = Foreign_Object.lookup("__schema")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                var v2 = Foreign_Object.lookup("directives")(v1.value0.value0);
                if (v2 instanceof Data_Maybe.Just && v2.value0 instanceof Prospero_ResponseValue.ListValue) {
                    return Data_Array.mapMaybe(extractName)(v2.value0.value0);
                };
                return [  ];
            };
            return [  ];
        };
        return [  ];
    };
})();
var expectedSDL = /* #__PURE__ */ Data_String_Common.joinWith("\x0a\x0a")([ /* #__PURE__ */ Data_String_Common.joinWith("\x0a")([ "type Query {", "  character(name: String!): Character", "  characters: [Character!]!", "}" ]), /* #__PURE__ */ Data_String_Common.joinWith("\x0a")([ "type Character {", "  age: Int!", "  name: String!", "}" ]) ]);
var excludedSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "secret";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaExcluded(gqlSchemaOm))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcludedExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "visible";
    }
})(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()))({
    visible: /* #__PURE__ */ pure("hello"),
    secret: /* #__PURE__ */ Prospero_Metadata.excluded(/* #__PURE__ */ pure("hidden"))
});
var enumSchema = /* #__PURE__ */ (function () {
    return Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull(Prospero_Schema.gqlSchemaFieldsCons({
        reflectSymbol: function () {
            return "episode";
        }
    })(Prospero_Schema.gqlSchemaOm(gqlSchema5))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
        episode: pure(Empire.value)
    });
})();
var dummyType = /* #__PURE__ */ (function () {
    return new Prospero_Types.NamedType({
        kind: Prospero_Types["Object"].value,
        name: "Query",
        description: Data_Maybe.Nothing.value,
        fields: [  ],
        enumValues: [  ],
        possibleTypes: [  ],
        keys: [  ]
    });
})();
var dateSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "date";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ gqlSchema(DateTimeIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindScalarGqlN(DateTimeIsSymbol)())))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    date: /* #__PURE__ */ pure("2024-01-01")
});
var costSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "health";
    }
})(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ gqlSchemaFieldsCons3(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(/* #__PURE__ */ gqlSchema(CostUserIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(CostUserIsSymbol)()()(/* #__PURE__ */ gqlSchemaFieldsCons(/* #__PURE__ */ gqlSchemaFieldsCons5(/* #__PURE__ */ Prospero_Schema.gqlSchemaCost(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(/* #__PURE__ */ gqlSchema(CostPostIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(CostPostIsSymbol)()()(gqlSchemaFieldsCons6)))))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(/* #__PURE__ */ Prospero_Metadata.hasGqlCostCost({
    reflectType: function () {
        return 5;
    }
}))(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlCost(Prospero_Metadata.hasGqlCacheControl))(/* #__PURE__ */ Prospero_Metadata.hasGqlNameCost(Prospero_Metadata.hasGqlName))(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())))))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()))({
    users: /* #__PURE__ */ pure([ {
        name: "Alice",
        posts: /* #__PURE__ */ Prospero_Metadata.cost([ {
            title: "Hello"
        } ])
    } ]),
    health: /* #__PURE__ */ pure("ok")
});
var contains = function (needle) {
    return function (haystack) {
        return Data_Maybe.isJust(Data_String_CodePoints.indexOf(needle)(haystack));
    };
};
var cacheControlSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "me";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaPrivate(gqlSchemaOm))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlPrivate(Prospero_Metadata.hasGqlCacheControl))(/* #__PURE__ */ Prospero_Metadata.hasGqlNamePrivate(Prospero_Metadata.hasGqlName))(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ gqlSchemaFieldsCons5(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaxAge(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(/* #__PURE__ */ gqlSchema(CachedPostIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(CachedPostIsSymbol)()()(gqlSchemaFieldsCons6))))))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlMaxAge({
    reflectType: function () {
        return 60;
    }
}))(/* #__PURE__ */ Prospero_Metadata.hasGqlNameMaxAge(Prospero_Metadata.hasGqlName))(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()))({
    posts: /* #__PURE__ */ Prospero_Metadata.maxAge(/* #__PURE__ */ pure([ {
        title: "Hello"
    } ])),
    me: /* #__PURE__ */ Prospero_Metadata["private"](/* #__PURE__ */ pure("Alice"))
});
var bob = {
    name: "Bob",
    age: 25
};
var unionSchema = /* #__PURE__ */ (function () {
    return Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull(Prospero_Schema.gqlSchemaFieldsCons({
        reflectSymbol: function () {
            return "search";
        }
    })(Prospero_Schema.gqlSchemaOm(gqlSchema4))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
        search: pure(new AsDroid(bob))
    });
})();
var alice = {
    name: "Alice",
    age: 30
};
var queries = {
    characters: /* #__PURE__ */ pure([ alice, bob ]),
    character: function (v) {
        return pure((function () {
            if (v.name === "Alice") {
                return new Data_Maybe.Just(alice);
            };
            if (v.name === "Bob") {
                return new Data_Maybe.Just(bob);
            };
            return Data_Maybe.Nothing.value;
        })());
    }
};
var noIntrospectionSchema = /* #__PURE__ */ Prospero_RootResolver["mkSchema$prime"](gqlSchemaRecordGqlNonNull1)({
    introspection: false
})(queries);
var subscriptionSchema = function (source) {
    return mkSchemaWithSubscriptions(queries)({
        newMessage: source
    });
};
var testSchema = /* #__PURE__ */ mkSchema(queries);
var serverQueries = {
    hello: /* #__PURE__ */ pure("world"),
    characters: /* #__PURE__ */ pure([ alice, bob ]),
    character: function (v) {
        return pure((function () {
            if (v.name === "Alice") {
                return new Data_Maybe.Just(alice);
            };
            if (v.name === "Bob") {
                return new Data_Maybe.Just(bob);
            };
            return Data_Maybe.Nothing.value;
        })());
    }
};
var startTestServer = function __do() {
    var server = Yoga_Fastify_Fastify.fastify()({})();
    Prospero_Fastify.serveGraphQL(mkSchema1(serverQueries))(Prospero_Fastify.runSimple)(server)();
    return server;
};
var main = /* #__PURE__ */ Effect_Aff.launchAff_(/* #__PURE__ */ Test_Spec_Runner.runSpec()([ Test_Spec_Reporter_Console.consoleReporter ])(/* #__PURE__ */ describe("Prospero")(/* #__PURE__ */ discard2(/* #__PURE__ */ describe("Schema resolution")(/* #__PURE__ */ discard2(/* #__PURE__ */ it("resolves scalar fields")(/* #__PURE__ */ (function () {
    var step = testResolve(alice);
    return bind(runTestOm(Prospero_Execution.executeStep([  ])([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ])(step)))(function (result) {
        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
            age: new Prospero_ResponseValue.IntValue(30),
            name: new Prospero_ResponseValue.StringValue("Alice")
        })));
    });
})()))(function () {
    return discard2(it("resolves array fields")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
            characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                name: new Prospero_ResponseValue.StringValue("Alice")
            })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                name: new Prospero_ResponseValue.StringValue("Bob")
            })) ])
        })));
    })))(function () {
        return discard2(it("resolves fields with arguments")((function () {
            var args = fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]);
            return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("character")(args)([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ])))(function (result) {
                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                    character: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                        age: new Prospero_ResponseValue.IntValue(30),
                        name: new Prospero_ResponseValue.StringValue("Alice")
                    }))
                })));
            });
        })()))(function () {
            return it("resolves missing field arguments to null")((function () {
                var args = fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Nobody")) ]);
                return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("character")(args)([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                    return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                        character: Prospero_ResponseValue.NullValue.value
                    })));
                });
            })());
        });
    });
})))(function () {
    return discard2(describe("SDL generation")(it("renders the schema as GraphQL SDL")((function () {
        var sdl = Prospero_SDL.toSDL(testSchema);
        return shouldEqual2(sdl)(expectedSDL);
    })())))(function () {
        return discard2(describe("Query parsing")(discard2(it("parses simple fields")(shouldEqual3(Prospero_Parser.parseQuery("{ name age }"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]))))(function () {
            return discard2(it("parses nested selections")(shouldEqual3(Prospero_Parser.parseQuery("{ characters { name } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                return discard2(it("parses fields with arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ character(name: \"Alice\") { name age } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                    return discard2(it("parses named queries")(shouldEqual3(Prospero_Parser.parseQuery("query GetCharacters { characters { name } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                        return discard2(it("parses integer arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ user(age: 30) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("user")(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_InputValue.InputInt(30)) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                            return discard2(it("parses boolean arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ users(active: true) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("users")(fromFoldable([ new Data_Tuple.Tuple("active", new Prospero_InputValue.InputBoolean(true)) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                return discard2(it("parses null arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ user(name: null) { age } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("user")(fromFoldable([ new Data_Tuple.Tuple("name", Prospero_InputValue.InputNull.value) ]))([ Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                                    return discard2(it("parses mutation operations")(shouldEqual3(Prospero_Parser.parseQuery("mutation CreateUser { createUser { name } }"))(new Data_Either.Right([ Prospero_Execution.field("createUser")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                        return discard2(it("parses subscription operations")(shouldEqual3(Prospero_Parser.parseQuery("subscription OnMessage { newMessage { text } }"))(new Data_Either.Right([ Prospero_Execution.field("newMessage")([ Prospero_Execution.field("text")([  ]) ]) ]))))(function () {
                                            return discard2(it("parses variable definitions")(shouldEqual3(Prospero_Parser.parseQuery("query GetChar($name: String!) { character(name: \"x\") { age } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("x")) ]))([ Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                                                return discard2(it("applies @skip directive")(shouldEqual3(Prospero_Parser.parseQuery("{ name @skip(if: true) age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ]))))(function () {
                                                    return discard2(it("parses block strings")(shouldEqual3(Prospero_Parser.parseQuery("{ field(desc: \"\"\"hello world\"\"\") { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("field")(fromFoldable([ new Data_Tuple.Tuple("desc", new Prospero_InputValue.InputString("hello world")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                                        return discard2(it("parses enum values")(shouldEqual3(Prospero_Parser.parseQuery("{ hero(episode: EMPIRE) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("hero")(fromFoldable([ new Data_Tuple.Tuple("episode", new Prospero_InputValue.InputEnum("EMPIRE")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                                            return discard2(it("parses multiple arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ user(name: \"Alice\", age: 30) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("user")(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_InputValue.InputInt(30)), new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                                                return it("parses comments")(shouldEqual3(Prospero_Parser.parseQuery("{ # this is a comment\x0a  name\x0a  age\x0a}"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ])));
                                                            });
                                                        });
                                                    });
                                                });
                                            });
                                        });
                                    });
                                });
                            });
                        });
                    });
                });
            });
        })))(function () {
            return discard2(describe("Aliases")(discard2(it("parses alias on field")(shouldEqual3(Prospero_Parser.parseQuery("{ n: name }"))(new Data_Either.Right([ new Prospero_Execution.Field({
                responseKey: "n",
                fieldName: "name"
            }, [  ]) ]))))(function () {
                return discard2(it("parses alias on field with arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ a: character(name: \"Alice\") { name } }"))(new Data_Either.Right([ new Prospero_Execution.FieldWithArgs({
                    responseKey: "a",
                    fieldName: "character"
                }, fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]), [ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                    return it("executes alias with correct response key")((function () {
                        var v = Prospero_Parser.parseQuery("{ a: character(name: \"Alice\") { name } }");
                        if (v instanceof Data_Either.Left) {
                            return fail(v.value0);
                        };
                        if (v instanceof Data_Either.Right) {
                            return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                    a: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                        name: new Prospero_ResponseValue.StringValue("Alice")
                                    }))
                                })));
                            });
                        };
                        throw new Error("Failed pattern match at Test.Main (line 287, column 9 - line 296, column 16): " + [ v.constructor.name ]);
                    })());
                });
            })))(function () {
                return discard2(describe("Fragments")(discard2(it("inlines fragment spread")(shouldEqual3(Prospero_Parser.parseQuery("fragment CharFields on Character { name age } query { character(name: \"Alice\") { ...CharFields } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                    return discard2(it("inlines inline fragment")(shouldEqual3(Prospero_Parser.parseQuery("{ characters { ... { name age } } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                        return discard2(it("inlines inline fragment with type condition")(shouldEqual3(Prospero_Parser.parseQuery("{ characters { ... on Character { name } } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                            return discard2(it("drops unknown fragment spread")(shouldEqual3(Prospero_Parser.parseQuery("{ ...Unknown }"))(new Data_Either.Right([  ]))))(function () {
                                return it("executes fragment spread end-to-end")((function () {
                                    var v = Prospero_Parser.parseQuery("fragment F on Character { name } query { character(name: \"Alice\") { ...F } }");
                                    if (v instanceof Data_Either.Left) {
                                        return fail(v.value0);
                                    };
                                    if (v instanceof Data_Either.Right) {
                                        return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                character: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                    name: new Prospero_ResponseValue.StringValue("Alice")
                                                }))
                                            })));
                                        });
                                    };
                                    throw new Error("Failed pattern match at Test.Main (line 322, column 9 - line 331, column 16): " + [ v.constructor.name ]);
                                })());
                            });
                        });
                    });
                })))(function () {
                    return discard2(describe("Variables")(discard2(it("substitutes variable in argument")((function () {
                        var vars = fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_InputValue.InputString("Alice")) ]);
                        return shouldEqual4(Prospero_Parser.parseOperation("query($n: String!) { character(name: $n) { name } }")(vars))(new Data_Either.Right({
                            operationType: Prospero_Parser_AST.Query.value,
                            selections: [ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]
                        }));
                    })()))(function () {
                        return discard2(it("defaults missing variable to null")(shouldEqual4(Prospero_Parser.parseOperation("query($n: String) { character(name: $n) { name } }")(Data_Map_Internal.empty))(new Data_Either.Right({
                            operationType: Prospero_Parser_AST.Query.value,
                            selections: [ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", Prospero_InputValue.InputNull.value) ]))([ Prospero_Execution.field("name")([  ]) ]) ]
                        }))))(function () {
                            return it("executes query with variable substitution")((function () {
                                var vars = fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_InputValue.InputString("Alice")) ]);
                                var v = Prospero_Parser.parseOperation("query($n: String!) { character(name: $n) { name age } }")(vars);
                                if (v instanceof Data_Either.Left) {
                                    return fail(v.value0);
                                };
                                if (v instanceof Data_Either.Right) {
                                    return bind(runTestOm(Prospero_RootResolver.executeOperation(testSchema)(v.value0)))(function (result) {
                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                            character: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                age: new Prospero_ResponseValue.IntValue(30),
                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                            }))
                                        })));
                                    });
                                };
                                throw new Error("Failed pattern match at Test.Main (line 359, column 9 - line 370, column 16): " + [ v.constructor.name ]);
                            })());
                        });
                    })))(function () {
                        return discard2(describe("Directives")(discard2(it("@skip(if: false) keeps field")(shouldEqual3(Prospero_Parser.parseQuery("{ name @skip(if: false) age }"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]))))(function () {
                            return discard2(it("@include(if: true) keeps field")(shouldEqual3(Prospero_Parser.parseQuery("{ name @include(if: true) age }"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]))))(function () {
                                return discard2(it("@include(if: false) removes field")(shouldEqual3(Prospero_Parser.parseQuery("{ name @include(if: false) age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ]))))(function () {
                                    return discard2(it("@skip with variable")((function () {
                                        var vars = fromFoldable([ new Data_Tuple.Tuple("s", new Prospero_InputValue.InputBoolean(true)) ]);
                                        return shouldEqual4(Prospero_Parser.parseOperation("query($s: Boolean!) { name @skip(if: $s) age }")(vars))(new Data_Either.Right({
                                            operationType: Prospero_Parser_AST.Query.value,
                                            selections: [ Prospero_Execution.field("age")([  ]) ]
                                        }));
                                    })()))(function () {
                                        return discard2(it("@include with variable")((function () {
                                            var vars = fromFoldable([ new Data_Tuple.Tuple("i", new Prospero_InputValue.InputBoolean(false)) ]);
                                            return shouldEqual4(Prospero_Parser.parseOperation("query($i: Boolean!) { name @include(if: $i) age }")(vars))(new Data_Either.Right({
                                                operationType: Prospero_Parser_AST.Query.value,
                                                selections: [ Prospero_Execution.field("age")([  ]) ]
                                            }));
                                        })()))(function () {
                                            return discard2(it("directive on fragment spread")(shouldEqual3(Prospero_Parser.parseQuery("fragment F on T { name } query { ...F @skip(if: true) age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ]))))(function () {
                                                return it("directive on inline fragment")(shouldEqual3(Prospero_Parser.parseQuery("{ ... @skip(if: true) { name } age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ])));
                                            });
                                        });
                                    });
                                });
                            });
                        })))(function () {
                            return discard2(describe("Operation dispatch")(discard2(it("returns Query operation type")((function () {
                                var v = Prospero_Parser.parseOperation("query { name }")(Data_Map_Internal.empty);
                                if (v instanceof Data_Either.Left) {
                                    return fail(v.value0);
                                };
                                if (v instanceof Data_Either.Right) {
                                    return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Query.value);
                                };
                                throw new Error("Failed pattern match at Test.Main (line 410, column 9 - line 412, column 59): " + [ v.constructor.name ]);
                            })()))(function () {
                                return discard2(it("returns Mutation operation type")((function () {
                                    var v = Prospero_Parser.parseOperation("mutation { doThing }")(Data_Map_Internal.empty);
                                    if (v instanceof Data_Either.Left) {
                                        return fail(v.value0);
                                    };
                                    if (v instanceof Data_Either.Right) {
                                        return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Mutation.value);
                                    };
                                    throw new Error("Failed pattern match at Test.Main (line 415, column 9 - line 417, column 62): " + [ v.constructor.name ]);
                                })()))(function () {
                                    return discard2(it("returns Subscription operation type")((function () {
                                        var v = Prospero_Parser.parseOperation("subscription { onEvent }")(Data_Map_Internal.empty);
                                        if (v instanceof Data_Either.Left) {
                                            return fail(v.value0);
                                        };
                                        if (v instanceof Data_Either.Right) {
                                            return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Subscription.value);
                                        };
                                        throw new Error("Failed pattern match at Test.Main (line 420, column 9 - line 422, column 66): " + [ v.constructor.name ]);
                                    })()))(function () {
                                        return discard2(it("shorthand defaults to Query")((function () {
                                            var v = Prospero_Parser.parseOperation("{ name }")(Data_Map_Internal.empty);
                                            if (v instanceof Data_Either.Left) {
                                                return fail(v.value0);
                                            };
                                            if (v instanceof Data_Either.Right) {
                                                return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Query.value);
                                            };
                                            throw new Error("Failed pattern match at Test.Main (line 425, column 9 - line 427, column 59): " + [ v.constructor.name ]);
                                        })()))(function () {
                                            return it("executes mutation against mutation step")((function () {
                                                var mutations = {
                                                    greet: pure("hello")
                                                };
                                                var schema = mkSchemaWithMutations(queries)(mutations);
                                                var v = Prospero_Parser.parseOperation("mutation { greet }")(Data_Map_Internal.empty);
                                                if (v instanceof Data_Either.Left) {
                                                    return fail(v.value0);
                                                };
                                                if (v instanceof Data_Either.Right) {
                                                    return bind(runTestOm(Prospero_RootResolver.executeOperation(schema)(v.value0)))(function (result) {
                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                            greet: new Prospero_ResponseValue.StringValue("hello")
                                                        })));
                                                    });
                                                };
                                                throw new Error("Failed pattern match at Test.Main (line 432, column 9 - line 437, column 70): " + [ v.constructor.name ]);
                                            })());
                                        });
                                    });
                                });
                            })))(function () {
                                return discard2(describe("Enums")(discard2(it("resolves enum value")((function () {
                                    var step = resolve3(NewHope.value);
                                    return bind(runTestOm(Prospero_Execution.executeStep([  ])([  ])(step)))(function (result) {
                                        return shouldEqual1(result)(new Prospero_ResponseValue.EnumValue("NewHope"));
                                    });
                                })()))(function () {
                                    return discard2(it("parses enum as input via FromInputValue")((function () {
                                        var parsed = fromInputValue1(new Prospero_InputValue.InputEnum("Empire"));
                                        return shouldEqual19(parsed)(new Data_Maybe.Just(Empire.value));
                                    })()))(function () {
                                        return discard2(it("rejects unknown enum value")((function () {
                                            var parsed = fromInputValue1(new Prospero_InputValue.InputEnum("Unknown"));
                                            return shouldEqual19(parsed)(Data_Maybe.Nothing.value);
                                        })()))(function () {
                                            return discard2(it("resolves enum in schema field")(bind(runTestOm(Prospero_RootResolver.executeQuery(enumSchema)([ Prospero_Execution.field("episode")([  ]) ])))(function (result) {
                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                    episode: new Prospero_ResponseValue.EnumValue("Empire")
                                                })));
                                            })))(function () {
                                                return it("renders enum SDL")((function () {
                                                    var sdl = Prospero_SDL.toSDL(enumSchema);
                                                    return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Query {", "  episode: Episode!", "}" ]), Data_String_Common.joinWith("\x0a")([ "enum Episode {", "  NewHope", "  Empire", "  Jedi", "}" ]) ]));
                                                })());
                                            });
                                        });
                                    });
                                })))(function () {
                                    return discard2(describe("Unions")(discard2(it("resolves union member")((function () {
                                        var step = resolve2(new AsHuman(alice));
                                        return bind(runTestOm(Prospero_Execution.executeStep([  ])([ Prospero_Execution.field("name")([  ]) ])(step)))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                            })));
                                        });
                                    })()))(function () {
                                        return discard2(it("resolves union in schema field")(bind(runTestOm(Prospero_RootResolver.executeQuery(unionSchema)([ Prospero_Execution.field("search")([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                search: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                    name: new Prospero_ResponseValue.StringValue("Bob")
                                                }))
                                            })));
                                        })))(function () {
                                            return it("renders union SDL")((function () {
                                                var sdl = Prospero_SDL.toSDL(unionSchema);
                                                return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Query {", "  search: SearchResult!", "}" ]), "union SearchResult = Character | Character" ]));
                                            })());
                                        });
                                    })))(function () {
                                        return discard2(describe("Introspection")(discard2(it("__typename on nested object")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("characters")([ Prospero_Execution.field("__typename")([  ]), Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                    "__typename": new Prospero_ResponseValue.StringValue("Character"),
                                                    name: new Prospero_ResponseValue.StringValue("Alice")
                                                })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                    "__typename": new Prospero_ResponseValue.StringValue("Character"),
                                                    name: new Prospero_ResponseValue.StringValue("Bob")
                                                })) ])
                                            })));
                                        })))(function () {
                                            return discard2(it("__typename on query root")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__typename")([  ]) ])))(function (result) {
                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                    "__typename": new Prospero_ResponseValue.StringValue("Query")
                                                })));
                                            })))(function () {
                                                return discard2(it("__schema queryType")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("queryType")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                    return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                        "__schema": new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                            queryType: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                name: new Prospero_ResponseValue.StringValue("Query")
                                                            }))
                                                        }))
                                                    })));
                                                })))(function () {
                                                    return discard2(it("__schema types includes user and built-in types")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("types")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                        var typeNames = extractTypeNames(result);
                                                        return discard3(shouldEqual6(elem("Query")(typeNames))(true))(function () {
                                                            return discard3(shouldEqual6(elem("Character")(typeNames))(true))(function () {
                                                                return discard3(shouldEqual6(elem("String")(typeNames))(true))(function () {
                                                                    return discard3(shouldEqual6(elem("Int")(typeNames))(true))(function () {
                                                                        return shouldEqual6(elem("Boolean")(typeNames))(true);
                                                                    });
                                                                });
                                                            });
                                                        });
                                                    })))(function () {
                                                        return discard2(it("__type by name")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("__type")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Character")) ]))([ Prospero_Execution.field("kind")([  ]), Prospero_Execution.field("name")([  ]), Prospero_Execution.field("fields")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                "__type": new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                    kind: new Prospero_ResponseValue.EnumValue("OBJECT"),
                                                                    name: new Prospero_ResponseValue.StringValue("Character"),
                                                                    fields: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                        name: new Prospero_ResponseValue.StringValue("age")
                                                                    })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                        name: new Prospero_ResponseValue.StringValue("name")
                                                                    })) ])
                                                                }))
                                                            })));
                                                        })))(function () {
                                                            return discard2(it("__type unknown returns null")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("__type")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Unknown")) ]))([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                    "__type": Prospero_ResponseValue.NullValue.value
                                                                })));
                                                            })))(function () {
                                                                return discard2(it("__schema directives")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("directives")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                                    var directiveNames = extractDirectiveNames(result);
                                                                    return discard3(shouldEqual6(elem("skip")(directiveNames))(true))(function () {
                                                                        return shouldEqual6(elem("include")(directiveNames))(true);
                                                                    });
                                                                })))(function () {
                                                                    return it("end-to-end parsed __typename query")((function () {
                                                                        var v = Prospero_Parser.parseQuery("{ characters { __typename name } }");
                                                                        if (v instanceof Data_Either.Left) {
                                                                            return fail(v.value0);
                                                                        };
                                                                        if (v instanceof Data_Either.Right) {
                                                                            return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                    characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                        "__typename": new Prospero_ResponseValue.StringValue("Character"),
                                                                                        name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                    })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                        "__typename": new Prospero_ResponseValue.StringValue("Character"),
                                                                                        name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                    })) ])
                                                                                })));
                                                                            });
                                                                        };
                                                                        throw new Error("Failed pattern match at Test.Main (line 576, column 9 - line 587, column 16): " + [ v.constructor.name ]);
                                                                    })());
                                                                });
                                                            });
                                                        });
                                                    });
                                                });
                                            });
                                        })))(function () {
                                            return discard2(describe("End-to-end")(discard2(it("parses and executes a query")((function () {
                                                var v = Prospero_Parser.parseQuery("{ character(name: \"Alice\") { name age } }");
                                                if (v instanceof Data_Either.Left) {
                                                    return fail(v.value0);
                                                };
                                                if (v instanceof Data_Either.Right) {
                                                    return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                            character: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                age: new Prospero_ResponseValue.IntValue(30),
                                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                                            }))
                                                        })));
                                                    });
                                                };
                                                throw new Error("Failed pattern match at Test.Main (line 591, column 9 - line 602, column 16): " + [ v.constructor.name ]);
                                            })()))(function () {
                                                return it("parses and executes a list query")((function () {
                                                    var v = Prospero_Parser.parseQuery("{ characters { name } }");
                                                    if (v instanceof Data_Either.Left) {
                                                        return fail(v.value0);
                                                    };
                                                    if (v instanceof Data_Either.Right) {
                                                        return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                    name: new Prospero_ResponseValue.StringValue("Alice")
                                                                })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                    name: new Prospero_ResponseValue.StringValue("Bob")
                                                                })) ])
                                                            })));
                                                        });
                                                    };
                                                    throw new Error("Failed pattern match at Test.Main (line 605, column 9 - line 616, column 16): " + [ v.constructor.name ]);
                                                })());
                                            })))(function () {
                                                return discard2(describe("ID scalar")(discard2(it("resolves ID field")((function () {
                                                    var schema = mkSchema2({
                                                        id: pure("abc-123")
                                                    });
                                                    return bind(runTestOm(Prospero_RootResolver.executeQuery(schema)([ Prospero_Execution.field("id")([  ]) ])))(function (result) {
                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                            id: new Prospero_ResponseValue.StringValue("abc-123")
                                                        })));
                                                    });
                                                })()))(function () {
                                                    return discard2(it("renders ID in SDL")((function () {
                                                        var sdl = Prospero_SDL.toSDL(idSchema);
                                                        return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Query {", "  userId: ID!", "}" ]) ]));
                                                    })()))(function () {
                                                        return discard2(it("parses ID as argument from string")((function () {
                                                            var parsed = fromInputValue(new Prospero_InputValue.InputString("abc"));
                                                            return shouldEqual7(parsed)(new Data_Maybe.Just("abc"));
                                                        })()))(function () {
                                                            return it("parses ID as argument from int")((function () {
                                                                var parsed = fromInputValue(new Prospero_InputValue.InputInt(42));
                                                                return shouldEqual7(parsed)(new Data_Maybe.Just("42"));
                                                            })());
                                                        });
                                                    });
                                                })))(function () {
                                                    return discard2(describe("Interfaces")(discard2(it("resolves interface type")((function () {
                                                        var node = {
                                                            id: "node-1",
                                                            label: "Test"
                                                        };
                                                        var step = resolve1(node);
                                                        return bind(runTestOm(Prospero_Execution.executeStep([  ])([ Prospero_Execution.field("id")([  ]), Prospero_Execution.field("label")([  ]) ])(step)))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                id: new Prospero_ResponseValue.StringValue("node-1"),
                                                                label: new Prospero_ResponseValue.StringValue("Test")
                                                            })));
                                                        });
                                                    })()))(function () {
                                                        return discard2(it("renders interface SDL")((function () {
                                                            var sdl = Prospero_SDL.toSDL(nodeSchema);
                                                            return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Query {", "  node: Node!", "}" ]), Data_String_Common.joinWith("\x0a")([ "interface Node {", "  id: ID!", "  label: String!", "}" ]) ]));
                                                        })()))(function () {
                                                            return it("introspects interface as INTERFACE kind")(bind(runTestOm(Prospero_RootResolver.executeQuery(nodeSchema)([ Prospero_Execution.fieldWithArgs("__type")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Node")) ]))([ Prospero_Execution.field("kind")([  ]), Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                    "__type": new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                        kind: new Prospero_ResponseValue.EnumValue("INTERFACE"),
                                                                        name: new Prospero_ResponseValue.StringValue("Node")
                                                                    }))
                                                                })));
                                                            }));
                                                        });
                                                    })))(function () {
                                                        return discard2(describe("Custom scalars")(discard2(it("resolves custom scalar")(bind(runTestOm(Prospero_RootResolver.executeQuery(dateSchema)([ Prospero_Execution.field("date")([  ]) ])))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                date: new Prospero_ResponseValue.StringValue("2024-01-01")
                                                            })));
                                                        })))(function () {
                                                            return it("renders custom scalar in SDL")((function () {
                                                                var sdl = Prospero_SDL.toSDL(dateSchema);
                                                                return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Query {", "  date: DateTime!", "}" ]), "scalar DateTime" ]));
                                                            })());
                                                        })))(function () {
                                                            return discard2(describe("GraphQL errors")(discard2(it("creates basic error")((function () {
                                                                var err = Prospero_GraphQLError.mkError("Something went wrong");
                                                                return discard3(shouldEqual2(err.message)("Something went wrong"))(function () {
                                                                    return discard3(shouldEqual8(err.path)([  ]))(function () {
                                                                        return shouldEqual9(err.locations)([  ]);
                                                                    });
                                                                });
                                                            })()))(function () {
                                                                return discard2(it("creates error with path")((function () {
                                                                    var err = Prospero_GraphQLError.mkErrorAt("Not found")([ new Prospero_GraphQLError.PathField("user"), new Prospero_GraphQLError.PathField("name") ]);
                                                                    return shouldEqual8(err.path)([ new Prospero_GraphQLError.PathField("user"), new Prospero_GraphQLError.PathField("name") ]);
                                                                })()))(function () {
                                                                    return discard2(it("converts error to response value")((function () {
                                                                        var err = Prospero_GraphQLError.mkError("test error");
                                                                        var rv = Prospero_GraphQLError.errorToResponseValue(err);
                                                                        return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                            message: new Prospero_ResponseValue.StringValue("test error")
                                                                        })));
                                                                    })()))(function () {
                                                                        return discard2(it("converts error with path to response value")((function () {
                                                                            var err = Prospero_GraphQLError.mkErrorAt("fail")([ new Prospero_GraphQLError.PathField("x"), new Prospero_GraphQLError.PathIndex(0) ]);
                                                                            var rv = Prospero_GraphQLError.errorToResponseValue(err);
                                                                            return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                message: new Prospero_ResponseValue.StringValue("fail"),
                                                                                path: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.StringValue("x"), new Prospero_ResponseValue.IntValue(0) ])
                                                                            })));
                                                                        })()))(function () {
                                                                            return discard2(it("creates response with data only")((function () {
                                                                                var resp = Prospero_GraphQLError.mkResponse(new Prospero_ResponseValue.StringValue("ok"));
                                                                                return discard3(shouldEqual1(resp.data)(new Prospero_ResponseValue.StringValue("ok")))(function () {
                                                                                    return shouldEqual10(resp.errors)([  ]);
                                                                                });
                                                                            })()))(function () {
                                                                                return discard2(it("creates error-only response")((function () {
                                                                                    var resp = Prospero_GraphQLError.mkErrorResponse([ Prospero_GraphQLError.mkError("bad") ]);
                                                                                    return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                        return shouldEqual11(Data_Array.length(resp.errors))(1);
                                                                                    });
                                                                                })()))(function () {
                                                                                    return discard2(it("serializes response to value")((function () {
                                                                                        var resp = Prospero_GraphQLError.mkResponse(new Prospero_ResponseValue.StringValue("ok"));
                                                                                        var rv = Prospero_GraphQLError.responseToResponseValue(resp);
                                                                                        return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                            data: new Prospero_ResponseValue.StringValue("ok")
                                                                                        })));
                                                                                    })()))(function () {
                                                                                        return it("serializes error response includes errors array")((function () {
                                                                                            var resp = Prospero_GraphQLError.mkErrorResponse([ Prospero_GraphQLError.mkError("bad") ]);
                                                                                            var rv = Prospero_GraphQLError.responseToResponseValue(resp);
                                                                                            return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                data: Prospero_ResponseValue.NullValue.value,
                                                                                                errors: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                    message: new Prospero_ResponseValue.StringValue("bad")
                                                                                                })) ])
                                                                                            })));
                                                                                        })());
                                                                                    });
                                                                                });
                                                                            });
                                                                        });
                                                                    });
                                                                });
                                                            })))(function () {
                                                                return discard2(describe("Validation")(discard2(it("validates depth within limit")((function () {
                                                                    var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([  ]) ]) ];
                                                                    var errors = Prospero_Validation.validate([ Prospero_Validation.validateDepth(5) ])(sels)(dummyType);
                                                                    return shouldEqual10(errors)([  ]);
                                                                })()))(function () {
                                                                    return discard2(it("rejects query exceeding depth limit")((function () {
                                                                        var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([ Prospero_Execution.field("c")([ Prospero_Execution.field("d")([  ]) ]) ]) ]) ];
                                                                        var errors = Prospero_Validation.validate([ Prospero_Validation.validateDepth(2) ])(sels)(dummyType);
                                                                        return shouldEqual11(Data_Array.length(errors))(1);
                                                                    })()))(function () {
                                                                        return discard2(it("validates field count within limit")((function () {
                                                                            var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]) ];
                                                                            var errors = Prospero_Validation.validate([ Prospero_Validation.validateFieldCount(10) ])(sels)(dummyType);
                                                                            return shouldEqual10(errors)([  ]);
                                                                        })()))(function () {
                                                                            return discard2(it("rejects query exceeding field count limit")((function () {
                                                                                var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]), Prospero_Execution.field("c")([  ]) ];
                                                                                var errors = Prospero_Validation.validate([ Prospero_Validation.validateFieldCount(2) ])(sels)(dummyType);
                                                                                return shouldEqual11(Data_Array.length(errors))(1);
                                                                            })()))(function () {
                                                                                return discard2(it("validates complexity within limit")((function () {
                                                                                    var sels = [ Prospero_Execution.field("name")([  ]) ];
                                                                                    var errors = Prospero_Validation.validate([ Prospero_Validation.validateComplexity(100) ])(sels)(dummyType);
                                                                                    return shouldEqual10(errors)([  ]);
                                                                                })()))(function () {
                                                                                    return it("combines multiple validation rules")((function () {
                                                                                        var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([ Prospero_Execution.field("c")([ Prospero_Execution.field("d")([  ]) ]) ]) ]) ];
                                                                                        var errors = Prospero_Validation.validate([ Prospero_Validation.validateDepth(2), Prospero_Validation.validateFieldCount(2) ])(sels)(dummyType);
                                                                                        return shouldEqual11(Data_Array.length(errors))(2);
                                                                                    })());
                                                                                });
                                                                            });
                                                                        });
                                                                    });
                                                                })))(function () {
                                                                    return discard2(describe("Wrappers")(discard2(it("maxDepth wrapper rejects deep queries")((function () {
                                                                        var wrapper = Prospero_Wrapper.maxDepth(2);
                                                                        if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                            var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([ Prospero_Execution.field("c")([  ]) ]) ]) ];
                                                                            var errors = wrapper.value0(function (v) {
                                                                                return [  ];
                                                                            })(sels);
                                                                            return shouldEqual11(Data_Array.length(errors))(1);
                                                                        };
                                                                        return fail("Expected WrapValidation");
                                                                    })()))(function () {
                                                                        return discard2(it("maxDepth wrapper allows shallow queries")((function () {
                                                                            var wrapper = Prospero_Wrapper.maxDepth(5);
                                                                            if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                                var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([  ]) ]) ];
                                                                                var errors = wrapper.value0(function (v) {
                                                                                    return [  ];
                                                                                })(sels);
                                                                                return shouldEqual10(errors)([  ]);
                                                                            };
                                                                            return fail("Expected WrapValidation");
                                                                        })()))(function () {
                                                                            return discard2(it("maxFields wrapper rejects too many fields")((function () {
                                                                                var wrapper = Prospero_Wrapper.maxFields(2);
                                                                                if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                                    var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]), Prospero_Execution.field("c")([  ]) ];
                                                                                    var errors = wrapper.value0(function (v) {
                                                                                        return [  ];
                                                                                    })(sels);
                                                                                    return shouldEqual11(Data_Array.length(errors))(1);
                                                                                };
                                                                                return fail("Expected WrapValidation");
                                                                            })()))(function () {
                                                                                return it("maxFields wrapper allows within limit")((function () {
                                                                                    var wrapper = Prospero_Wrapper.maxFields(10);
                                                                                    if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                                        var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]) ];
                                                                                        var errors = wrapper.value0(function (v) {
                                                                                            return [  ];
                                                                                        })(sels);
                                                                                        return shouldEqual10(errors)([  ]);
                                                                                    };
                                                                                    return fail("Expected WrapValidation");
                                                                                })());
                                                                            });
                                                                        });
                                                                    })))(function () {
                                                                        return discard2(describe("Timeout wrapper")(it("timeout allows fast queries")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.timeout(5000) ])(testSchema)("{ characters { name } }")))(function (resp) {
                                                                            return discard3(shouldEqual10(resp.errors)([  ]))(function () {
                                                                                return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                    characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                        name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                    })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                        name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                    })) ])
                                                                                })));
                                                                            });
                                                                        }))))(function () {
                                                                            return discard2(describe("Wrapper integration")(discard2(it("maxDepth rejects deep query via queryWith")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxDepth(1) ])(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                    return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                });
                                                                            })))(function () {
                                                                                return discard2(it("maxDepth allows shallow query via queryWith")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxDepth(5) ])(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                    return discard3(shouldEqual10(resp.errors)([  ]))(function () {
                                                                                        return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                            characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                            })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                            })) ])
                                                                                        })));
                                                                                    });
                                                                                })))(function () {
                                                                                    return discard2(it("maxFields rejects query with too many fields")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxFields(1) ])(testSchema)("{ characters { name age } }")))(function (resp) {
                                                                                        return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                            return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                        });
                                                                                    })))(function () {
                                                                                        return it("multiple wrappers compose")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxDepth(10), Prospero_Wrapper.maxFields(1) ])(testSchema)("{ characters { name age } }")))(function (resp) {
                                                                                            return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                                return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                            });
                                                                                        }));
                                                                                    });
                                                                                });
                                                                            })))(function () {
                                                                                return discard2(describe("Schema transforms")(discard2(it("renames a type")((function () {
                                                                                    var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.renameType("Query")("RootQuery") ])(testSchema);
                                                                                    if (transformed.query instanceof Prospero_Types.NonNullType && transformed.query.value0 instanceof Prospero_Types.NamedType) {
                                                                                        return shouldEqual2(transformed.query.value0.value0.name)("RootQuery");
                                                                                    };
                                                                                    return fail("Expected NonNullType NamedType");
                                                                                })()))(function () {
                                                                                    return discard2(it("renames a field")((function () {
                                                                                        var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.renameField("Query")("characters")("heroes") ])(testSchema);
                                                                                        if (transformed.query instanceof Prospero_Types.NonNullType && transformed.query.value0 instanceof Prospero_Types.NamedType) {
                                                                                            var names = map(function (v) {
                                                                                                return v.name;
                                                                                            })(transformed.query.value0.value0.fields);
                                                                                            return discard3(shouldEqual6(elem("heroes")(names))(true))(function () {
                                                                                                return shouldEqual6(elem("characters")(names))(false);
                                                                                            });
                                                                                        };
                                                                                        return fail("Expected NonNullType NamedType");
                                                                                    })()))(function () {
                                                                                        return discard2(it("excludes a field")((function () {
                                                                                            var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.excludeField("Query")("characters") ])(testSchema);
                                                                                            if (transformed.query instanceof Prospero_Types.NonNullType && transformed.query.value0 instanceof Prospero_Types.NamedType) {
                                                                                                var names = map(function (v) {
                                                                                                    return v.name;
                                                                                                })(transformed.query.value0.value0.fields);
                                                                                                return shouldEqual6(elem("characters")(names))(false);
                                                                                            };
                                                                                            return fail("Expected NonNullType NamedType");
                                                                                        })()))(function () {
                                                                                            return discard2(it("executes with renamed type (step updated)")((function () {
                                                                                                var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.renameType("Query")("RootQuery") ])(testSchema);
                                                                                                return bind(runTestOm(Prospero_RootResolver.executeQuery(transformed)([ Prospero_Execution.field("__typename")([  ]) ])))(function (result) {
                                                                                                    return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                        "__typename": new Prospero_ResponseValue.StringValue("RootQuery")
                                                                                                    })));
                                                                                                });
                                                                                            })()))(function () {
                                                                                                return it("executes with excluded field (step updated)")((function () {
                                                                                                    var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.excludeField("Query")("characters") ])(testSchema);
                                                                                                    return bind(runTestOm(Prospero_RootResolver.executeQuery(transformed)([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                            characters: Prospero_ResponseValue.NullValue.value
                                                                                                        })));
                                                                                                    });
                                                                                                })());
                                                                                            });
                                                                                        });
                                                                                    });
                                                                                })))(function () {
                                                                                    return discard2(describe("HTTP adapter")(discard2(it("decodes a valid request")((function () {
                                                                                        var reqVal = new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                            query: new Prospero_ResponseValue.StringValue("{ name }")
                                                                                        }));
                                                                                        var v = Prospero_Http.decodeRequest(reqVal);
                                                                                        if (v instanceof Data_Either.Left) {
                                                                                            return fail(v.value0);
                                                                                        };
                                                                                        if (v instanceof Data_Either.Right) {
                                                                                            return discard3(shouldEqual2(v.value0.query)("{ name }"))(function () {
                                                                                                return discard3(shouldEqual12(v.value0.operationName)(Data_Maybe.Nothing.value))(function () {
                                                                                                    return shouldEqual13(v.value0.variables)(Data_Maybe.Nothing.value);
                                                                                                });
                                                                                            });
                                                                                        };
                                                                                        throw new Error("Failed pattern match at Test.Main (line 904, column 9 - line 909, column 48): " + [ v.constructor.name ]);
                                                                                    })()))(function () {
                                                                                        return discard2(it("decodes request with variables")((function () {
                                                                                            var reqVal = new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                query: new Prospero_ResponseValue.StringValue("query($n: String!) { character(name: $n) { name } }"),
                                                                                                variables: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                    n: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                }))
                                                                                            }));
                                                                                            var v = Prospero_Http.decodeRequest(reqVal);
                                                                                            if (v instanceof Data_Either.Left) {
                                                                                                return fail(v.value0);
                                                                                            };
                                                                                            if (v instanceof Data_Either.Right) {
                                                                                                return discard3(shouldEqual2(v.value0.query)("query($n: String!) { character(name: $n) { name } }"))(function () {
                                                                                                    if (v.value0.variables instanceof Data_Maybe.Nothing) {
                                                                                                        return fail("Expected variables");
                                                                                                    };
                                                                                                    if (v.value0.variables instanceof Data_Maybe.Just) {
                                                                                                        return shouldEqual11(Data_Map_Internal.size(v.value0.variables.value0))(1);
                                                                                                    };
                                                                                                    throw new Error("Failed pattern match at Test.Main (line 923, column 13 - line 925, column 57): " + [ v.value0.variables.constructor.name ]);
                                                                                                });
                                                                                            };
                                                                                            throw new Error("Failed pattern match at Test.Main (line 919, column 9 - line 925, column 57): " + [ v.constructor.name ]);
                                                                                        })()))(function () {
                                                                                            return discard2(it("rejects invalid request")((function () {
                                                                                                var v = Prospero_Http.decodeRequest(new Prospero_ResponseValue.StringValue("not an object"));
                                                                                                if (v instanceof Data_Either.Left) {
                                                                                                    return pure2(Data_Unit.unit);
                                                                                                };
                                                                                                if (v instanceof Data_Either.Right) {
                                                                                                    return fail("Expected error");
                                                                                                };
                                                                                                throw new Error("Failed pattern match at Test.Main (line 928, column 9 - line 930, column 43): " + [ v.constructor.name ]);
                                                                                            })()))(function () {
                                                                                                return discard2(it("executes a request end-to-end")((function () {
                                                                                                    var req = {
                                                                                                        query: "{ characters { name } }",
                                                                                                        operationName: Data_Maybe.Nothing.value,
                                                                                                        variables: Data_Maybe.Nothing.value
                                                                                                    };
                                                                                                    return bind(runTestOm(Prospero_Http.executeRequest(testSchema)(req)))(function (resp) {
                                                                                                        return discard3(shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                            characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                            })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                                            })) ])
                                                                                                        }))))(function () {
                                                                                                            return shouldEqual10(resp.errors)([  ]);
                                                                                                        });
                                                                                                    });
                                                                                                })()))(function () {
                                                                                                    return discard2(it("returns error for invalid query")((function () {
                                                                                                        var req = {
                                                                                                            query: "{ invalid syntax !@#",
                                                                                                            operationName: Data_Maybe.Nothing.value,
                                                                                                            variables: Data_Maybe.Nothing.value
                                                                                                        };
                                                                                                        return bind(runTestOm(Prospero_Http.executeRequest(testSchema)(req)))(function (resp) {
                                                                                                            return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                                                return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                                            });
                                                                                                        });
                                                                                                    })()))(function () {
                                                                                                        return discard2(it("executes request with variables")((function () {
                                                                                                            var req = {
                                                                                                                query: "query($n: String!) { character(name: $n) { name age } }",
                                                                                                                operationName: Data_Maybe.Nothing.value,
                                                                                                                variables: new Data_Maybe.Just(fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_InputValue.InputString("Alice")) ]))
                                                                                                            };
                                                                                                            return bind(runTestOm(Prospero_Http.executeRequest(testSchema)(req)))(function (resp) {
                                                                                                                return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                    character: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                        age: new Prospero_ResponseValue.IntValue(30),
                                                                                                                        name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                                    }))
                                                                                                                })));
                                                                                                            });
                                                                                                        })()))(function () {
                                                                                                            return discard2(it("encodes response to value")((function () {
                                                                                                                var resp = Prospero_GraphQLError.mkResponse(new Prospero_ResponseValue.IntValue(42));
                                                                                                                var encoded = Prospero_Http.encodeResponse(resp);
                                                                                                                return shouldEqual1(encoded)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                    data: new Prospero_ResponseValue.IntValue(42)
                                                                                                                })));
                                                                                                            })()))(function () {
                                                                                                                return it("executes query string via helper")(bind(runTestOm(Prospero_Http.query(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                                                    return discard3(shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                        characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                            name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                                        })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                            name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                                                        })) ])
                                                                                                                    }))))(function () {
                                                                                                                        return shouldEqual10(resp.errors)([  ]);
                                                                                                                    });
                                                                                                                }));
                                                                                                            });
                                                                                                        });
                                                                                                    });
                                                                                                });
                                                                                            });
                                                                                        });
                                                                                    })))(function () {
                                                                                        return discard2(describe("SDL improvements")(discard2(it("renders interface type in SDL")((function () {
                                                                                            var sdl = Prospero_SDL.toSDL(nodeSchema);
                                                                                            return shouldEqual6(contains("interface Node")(sdl))(true);
                                                                                        })()))(function () {
                                                                                            return discard2(it("renders custom scalar in SDL")((function () {
                                                                                                var sdl = Prospero_SDL.toSDL(dateSchema);
                                                                                                return shouldEqual6(contains("scalar DateTime")(sdl))(true);
                                                                                            })()))(function () {
                                                                                                return discard2(it("does not render built-in scalars")((function () {
                                                                                                    var sdl = Prospero_SDL.toSDL(testSchema);
                                                                                                    return discard3(shouldEqual6(contains("scalar String")(sdl))(false))(function () {
                                                                                                        return shouldEqual6(contains("scalar Int")(sdl))(false);
                                                                                                    });
                                                                                                })()))(function () {
                                                                                                    return discard2(it("renders deprecation on fields")((function () {
                                                                                                        var sdl = Prospero_SDL.toSDL(testSchema);
                                                                                                        return shouldEqual6(contains("@deprecated")(sdl))(false);
                                                                                                    })()))(function () {
                                                                                                        return discard2(it("renders Described fields in SDL")((function () {
                                                                                                            var sdl = Prospero_SDL.toSDL(profileSchema);
                                                                                                            return shouldEqual6(contains("\"\"\"The user's display name\"\"\"")(sdl))(true);
                                                                                                        })()))(function () {
                                                                                                            return discard2(it("renders Deprecated fields in SDL")((function () {
                                                                                                                var sdl = Prospero_SDL.toSDL(profileSchema);
                                                                                                                return shouldEqual6(contains("@deprecated(reason: \"Use displayName instead\")")(sdl))(true);
                                                                                                            })()))(function () {
                                                                                                                return discard2(it("renders both Described and Deprecated on same field")((function () {
                                                                                                                    var sdl = Prospero_SDL.toSDL(profileSchema);
                                                                                                                    return discard3(shouldEqual6(contains("\"\"\"A short biography\"\"\"")(sdl))(true))(function () {
                                                                                                                        return shouldEqual6(contains("bio")(sdl))(true);
                                                                                                                    });
                                                                                                                })()))(function () {
                                                                                                                    return it("resolves Described and Deprecated fields at runtime")(bind(runTestOm(Prospero_Http.query(profileSchema)("{ profile { displayName oldField bio } }")))(function (resp) {
                                                                                                                        return discard3(shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                            profile: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                displayName: new Prospero_ResponseValue.StringValue("Alice"),
                                                                                                                                oldField: new Prospero_ResponseValue.StringValue("legacy"),
                                                                                                                                bio: new Prospero_ResponseValue.StringValue("old bio")
                                                                                                                            }))
                                                                                                                        }))))(function () {
                                                                                                                            return shouldEqual10(resp.errors)([  ]);
                                                                                                                        });
                                                                                                                    }));
                                                                                                                });
                                                                                                            });
                                                                                                        });
                                                                                                    });
                                                                                                });
                                                                                            });
                                                                                        })))(function () {
                                                                                            return discard2(describe("DataLoader")(discard2(it("batches concurrent loads into one call")(bind(liftEffect(Effect_Ref["new"](0)))(function (batchCount) {
                                                                                                return bind(mkDataLoader(function (keys) {
                                                                                                    return discard3(liftEffect(Effect_Ref.modify_(function (v) {
                                                                                                        return v + 1 | 0;
                                                                                                    })(batchCount)))(function () {
                                                                                                        return pure2(fromFoldable(map(function (k) {
                                                                                                            return new Data_Tuple.Tuple(k, "val-" + k);
                                                                                                        })(keys)));
                                                                                                    });
                                                                                                }))(function (loader) {
                                                                                                    var toOm = function (aff) {
                                                                                                        return Yoga_Om.fromAff(aff);
                                                                                                    };
                                                                                                    return bind(runTestOm(Yoga_Om.inParallel([ toOm(load(loader)("a")), toOm(load(loader)("b")), toOm(load(loader)("c")) ])))(function (results) {
                                                                                                        return discard3(shouldEqual14(results)([ "val-a", "val-b", "val-c" ]))(function () {
                                                                                                            return bind(liftEffect(Effect_Ref.read(batchCount)))(function (count) {
                                                                                                                return shouldEqual11(count)(1);
                                                                                                            });
                                                                                                        });
                                                                                                    });
                                                                                                });
                                                                                            })))(function () {
                                                                                                return it("caches repeated loads")(bind(liftEffect(Effect_Ref["new"](0)))(function (batchCount) {
                                                                                                    return bind(mkDataLoader(function (keys) {
                                                                                                        return discard3(liftEffect(Effect_Ref.modify_(function (v) {
                                                                                                            return v + 1 | 0;
                                                                                                        })(batchCount)))(function () {
                                                                                                            return pure2(fromFoldable(map(function (k) {
                                                                                                                return new Data_Tuple.Tuple(k, "val-" + k);
                                                                                                            })(keys)));
                                                                                                        });
                                                                                                    }))(function (loader) {
                                                                                                        return bind(load(loader)("x"))(function (r1) {
                                                                                                            return bind(load(loader)("x"))(function (r2) {
                                                                                                                return discard3(shouldEqual2(r1)("val-x"))(function () {
                                                                                                                    return discard3(shouldEqual2(r2)("val-x"))(function () {
                                                                                                                        return bind(liftEffect(Effect_Ref.read(batchCount)))(function (count) {
                                                                                                                            return shouldEqual11(count)(1);
                                                                                                                        });
                                                                                                                    });
                                                                                                                });
                                                                                                            });
                                                                                                        });
                                                                                                    });
                                                                                                }));
                                                                                            })))(function () {
                                                                                                return discard2(describe("Input objects")(discard2(it("renders input type in SDL")((function () {
                                                                                                    var sdl = Prospero_SDL.toSDL(inputObjectSchema);
                                                                                                    return discard3(shouldEqual6(contains("input CreateUserInput")(sdl))(true))(function () {
                                                                                                        return discard3(shouldEqual6(contains("name: String!")(sdl))(true))(function () {
                                                                                                            return shouldEqual6(contains("email: String!")(sdl))(true);
                                                                                                        });
                                                                                                    });
                                                                                                })()))(function () {
                                                                                                    return discard2(it("renders argument as input type reference")((function () {
                                                                                                        var sdl = Prospero_SDL.toSDL(inputObjectSchema);
                                                                                                        return shouldEqual6(contains("createUser(input: CreateUserInput!): String!")(sdl))(true);
                                                                                                    })()))(function () {
                                                                                                        return it("executes mutation with input object")(bind(runTestOm(Prospero_Http.query(inputObjectSchema)("{ createUser(input: { name: \"Alice\", email: \"a@b.com\" }) }")))(function (resp) {
                                                                                                            return discard3(shouldEqual10(resp.errors)([  ]))(function () {
                                                                                                                return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                    createUser: new Prospero_ResponseValue.StringValue("Created: Alice")
                                                                                                                })));
                                                                                                            });
                                                                                                        }));
                                                                                                    });
                                                                                                })))(function () {
                                                                                                    return discard2(describe("Subscriptions")(discard2(it("renders subscription type in SDL")(bind(liftEffect(Prospero_Subscription.mkEventSource))(function (source) {
                                                                                                        var sdl = Prospero_SDL.toSDL(subscriptionSchema(source));
                                                                                                        return discard3(shouldEqual6(contains("type Subscription")(sdl))(true))(function () {
                                                                                                            return shouldEqual6(contains("newMessage: Message!")(sdl))(true);
                                                                                                        });
                                                                                                    })))(function () {
                                                                                                        return discard2(it("EventSource emits to subscribers")(bind(liftEffect(Prospero_Subscription.mkEventSource))(function (source) {
                                                                                                            return bind(liftEffect(Effect_Ref["new"]([  ])))(function (received) {
                                                                                                                return bind(liftEffect(Prospero_Subscription.subscribe(source)(function (msg) {
                                                                                                                    return Effect_Ref.modify_(function (v) {
                                                                                                                        return append1(v)([ msg ]);
                                                                                                                    })(received);
                                                                                                                })))(function () {
                                                                                                                    return discard3(liftEffect(Prospero_Subscription.emit(source)("hello")))(function () {
                                                                                                                        return discard3(liftEffect(Prospero_Subscription.emit(source)("world")))(function () {
                                                                                                                            return bind(liftEffect(Effect_Ref.read(received)))(function (msgs) {
                                                                                                                                return shouldEqual14(msgs)([ "hello", "world" ]);
                                                                                                                            });
                                                                                                                        });
                                                                                                                    });
                                                                                                                });
                                                                                                            });
                                                                                                        })))(function () {
                                                                                                            return it("unsubscribe stops delivery")(bind(liftEffect(Prospero_Subscription.mkEventSource))(function (source) {
                                                                                                                return bind(liftEffect(Effect_Ref["new"]([  ])))(function (received) {
                                                                                                                    return bind(liftEffect(Prospero_Subscription.subscribe(source)(function (msg) {
                                                                                                                        return Effect_Ref.modify_(function (v) {
                                                                                                                            return append1(v)([ msg ]);
                                                                                                                        })(received);
                                                                                                                    })))(function (unsub) {
                                                                                                                        return discard3(liftEffect(Prospero_Subscription.emit(source)("before")))(function () {
                                                                                                                            return discard3(liftEffect(unsub))(function () {
                                                                                                                                return discard3(liftEffect(Prospero_Subscription.emit(source)("after")))(function () {
                                                                                                                                    return bind(liftEffect(Effect_Ref.read(received)))(function (msgs) {
                                                                                                                                        return shouldEqual14(msgs)([ "before" ]);
                                                                                                                                    });
                                                                                                                                });
                                                                                                                            });
                                                                                                                        });
                                                                                                                    });
                                                                                                                });
                                                                                                            }));
                                                                                                        });
                                                                                                    })))(function () {
                                                                                                        return discard2(describe("Cost analysis")(discard2(it("maxCost rejects expensive queries")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxCost(costSchema.query)(5) ])(costSchema)("{ users { name posts { title } } }")))(function (resp) {
                                                                                                            return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                                                return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                                            });
                                                                                                        })))(function () {
                                                                                                            return discard2(it("maxCost allows cheap queries")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxCost(costSchema.query)(100) ])(costSchema)("{ users { name } }")))(function (resp) {
                                                                                                                return shouldEqual10(resp.errors)([  ]);
                                                                                                            })))(function () {
                                                                                                                return discard2(it("maxCost allows single cheap field")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxCost(costSchema.query)(3) ])(costSchema)("{ health }")))(function (resp) {
                                                                                                                    return shouldEqual10(resp.errors)([  ]);
                                                                                                                })))(function () {
                                                                                                                    return it("maxCost includes list multiplier")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxCost(costSchema.query)(3) ])(costSchema)("{ users { name } }")))(function (resp) {
                                                                                                                        return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                                                            return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                                                        });
                                                                                                                    }));
                                                                                                                });
                                                                                                            });
                                                                                                        })))(function () {
                                                                                                            return discard2(describe("Persisted queries")(discard2(it("caches and serves query by hash")(bind(liftEffect(Prospero_PersistedQueries.mkCache))(function (cache) {
                                                                                                                var hash = Prospero_Crypto.sha256("{ characters { name } }");
                                                                                                                var ext = new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                    persistedQuery: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                        version: new Prospero_ResponseValue.IntValue(1),
                                                                                                                        sha256Hash: new Prospero_ResponseValue.StringValue(hash)
                                                                                                                    }))
                                                                                                                }));
                                                                                                                return bind(runTestOm(Prospero_PersistedQueries.persistedQueries(cache)(Prospero_Http.executeRequest)(testSchema)({
                                                                                                                    query: "{ characters { name } }",
                                                                                                                    operationName: Data_Maybe.Nothing.value,
                                                                                                                    variables: Data_Maybe.Nothing.value
                                                                                                                })(ext)))(function (resp1) {
                                                                                                                    return discard3(shouldEqual10(resp1.errors)([  ]))(function () {
                                                                                                                        return bind(runTestOm(Prospero_PersistedQueries.persistedQueries(cache)(Prospero_Http.executeRequest)(testSchema)({
                                                                                                                            query: "",
                                                                                                                            operationName: Data_Maybe.Nothing.value,
                                                                                                                            variables: Data_Maybe.Nothing.value
                                                                                                                        })(ext)))(function (resp2) {
                                                                                                                            return discard3(shouldEqual10(resp2.errors)([  ]))(function () {
                                                                                                                                return shouldEqual1(resp2.data)(resp1.data);
                                                                                                                            });
                                                                                                                        });
                                                                                                                    });
                                                                                                                });
                                                                                                            })))(function () {
                                                                                                                return discard2(it("returns PersistedQueryNotFound for unknown hash")(bind(liftEffect(Prospero_PersistedQueries.mkCache))(function (cache) {
                                                                                                                    var ext = new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                        persistedQuery: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                            version: new Prospero_ResponseValue.IntValue(1),
                                                                                                                            sha256Hash: new Prospero_ResponseValue.StringValue("deadbeef")
                                                                                                                        }))
                                                                                                                    }));
                                                                                                                    return bind(runTestOm(Prospero_PersistedQueries.persistedQueries(cache)(Prospero_Http.executeRequest)(testSchema)({
                                                                                                                        query: "",
                                                                                                                        operationName: Data_Maybe.Nothing.value,
                                                                                                                        variables: Data_Maybe.Nothing.value
                                                                                                                    })(ext)))(function (resp) {
                                                                                                                        return discard3(shouldEqual11(Data_Array.length(resp.errors))(1))(function () {
                                                                                                                            return shouldEqual12(mapFlipped(Data_Array.head(resp.errors))(function (v) {
                                                                                                                                return v.message;
                                                                                                                            }))(new Data_Maybe.Just("PersistedQueryNotFound"));
                                                                                                                        });
                                                                                                                    });
                                                                                                                })))(function () {
                                                                                                                    return discard2(it("rejects query with wrong hash")(bind(liftEffect(Prospero_PersistedQueries.mkCache))(function (cache) {
                                                                                                                        var ext = new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                            persistedQuery: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                version: new Prospero_ResponseValue.IntValue(1),
                                                                                                                                sha256Hash: new Prospero_ResponseValue.StringValue("wronghash")
                                                                                                                            }))
                                                                                                                        }));
                                                                                                                        return bind(runTestOm(Prospero_PersistedQueries.persistedQueries(cache)(Prospero_Http.executeRequest)(testSchema)({
                                                                                                                            query: "{ characters { name } }",
                                                                                                                            operationName: Data_Maybe.Nothing.value,
                                                                                                                            variables: Data_Maybe.Nothing.value
                                                                                                                        })(ext)))(function (resp) {
                                                                                                                            return shouldEqual11(Data_Array.length(resp.errors))(1);
                                                                                                                        });
                                                                                                                    })))(function () {
                                                                                                                        return it("passes through when no extensions")(bind(liftEffect(Prospero_PersistedQueries.mkCache))(function (cache) {
                                                                                                                            return bind(runTestOm(Prospero_PersistedQueries.persistedQueries(cache)(Prospero_Http.executeRequest)(testSchema)({
                                                                                                                                query: "{ characters { name } }",
                                                                                                                                operationName: Data_Maybe.Nothing.value,
                                                                                                                                variables: Data_Maybe.Nothing.value
                                                                                                                            })(Prospero_ResponseValue.NullValue.value)))(function (resp) {
                                                                                                                                return shouldEqual10(resp.errors)([  ]);
                                                                                                                            });
                                                                                                                        }));
                                                                                                                    });
                                                                                                                });
                                                                                                            })))(function () {
                                                                                                                return discard2(describe("Apollo Tracing")(discard2(it("adds tracing extension to response")(bind(liftEffect(Prospero_Tracing.apolloTracing))(function (tracingWrappers) {
                                                                                                                    return bind(runTestOm(Prospero_Http.queryWith(tracingWrappers)(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                                                        return discard3(shouldEqual10(resp.errors)([  ]))(function () {
                                                                                                                            return shouldEqual6(Foreign_Object.member("tracing")(resp.extensions))(true);
                                                                                                                        });
                                                                                                                    });
                                                                                                                })))(function () {
                                                                                                                    return discard2(it("tracing contains version and duration")(bind(liftEffect(Prospero_Tracing.apolloTracing))(function (tracingWrappers) {
                                                                                                                        return bind(runTestOm(Prospero_Http.queryWith(tracingWrappers)(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                                                            var v = Foreign_Object.lookup("tracing")(resp.extensions);
                                                                                                                            if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                return discard3(shouldEqual15(Foreign_Object.lookup("version")(v.value0.value0))(new Data_Maybe.Just(new Prospero_ResponseValue.IntValue(1))))(function () {
                                                                                                                                    return shouldEqual6(Foreign_Object.member("duration")(v.value0.value0))(true);
                                                                                                                                });
                                                                                                                            };
                                                                                                                            return fail("Expected tracing object in extensions");
                                                                                                                        });
                                                                                                                    })))(function () {
                                                                                                                        return it("tracing includes field-level resolver traces")(bind(liftEffect(Prospero_Tracing.apolloTracing))(function (tracingWrappers) {
                                                                                                                            return bind(runTestOm(Prospero_Http.queryWith(tracingWrappers)(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                                                                var v = Foreign_Object.lookup("tracing")(resp.extensions);
                                                                                                                                if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                    var v1 = Foreign_Object.lookup("execution")(v.value0.value0);
                                                                                                                                    if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                        var v2 = Foreign_Object.lookup("resolvers")(v1.value0.value0);
                                                                                                                                        if (v2 instanceof Data_Maybe.Just && v2.value0 instanceof Prospero_ResponseValue.ListValue) {
                                                                                                                                            return discard3(shouldEqual6(Data_Array.length(v2.value0.value0) > 0)(true))(function () {
                                                                                                                                                var v3 = Data_Array.head(v2.value0.value0);
                                                                                                                                                if (v3 instanceof Data_Maybe.Just && v3.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                    return discard3(shouldEqual6(Foreign_Object.member("parentType")(v3.value0.value0))(true))(function () {
                                                                                                                                                        return discard3(shouldEqual6(Foreign_Object.member("fieldName")(v3.value0.value0))(true))(function () {
                                                                                                                                                            return discard3(shouldEqual6(Foreign_Object.member("duration")(v3.value0.value0))(true))(function () {
                                                                                                                                                                return shouldEqual6(Foreign_Object.member("startOffset")(v3.value0.value0))(true);
                                                                                                                                                            });
                                                                                                                                                        });
                                                                                                                                                    });
                                                                                                                                                };
                                                                                                                                                return fail("Expected resolver trace object");
                                                                                                                                            });
                                                                                                                                        };
                                                                                                                                        return fail("Expected resolvers array");
                                                                                                                                    };
                                                                                                                                    return fail("Expected execution object");
                                                                                                                                };
                                                                                                                                return fail("Expected tracing object in extensions");
                                                                                                                            });
                                                                                                                        }));
                                                                                                                    });
                                                                                                                })))(function () {
                                                                                                                    return discard2(describe("graphql-ws protocol")(discard2(it("responds to connection_init with connection_ack")(bind(liftEffect(Test_MockWS.mkMockWS))(function (ws) {
                                                                                                                        var handler = function (v) {
                                                                                                                            return pure1(pure1(Data_Unit.unit));
                                                                                                                        };
                                                                                                                        return discard3(liftEffect(Prospero_GraphQLWS.handleGraphQLWS(testSchema)(runTestAff)(handler)(ws)))(function () {
                                                                                                                            return discard3(liftEffect(Test_MockWS.mockReceive(ws)("{\"type\":\"connection_init\"}")))(function () {
                                                                                                                                return bind(liftEffect(Test_MockWS.mockSent(ws)))(function (sent) {
                                                                                                                                    var parsed = map(parseType)(sent);
                                                                                                                                    return shouldEqual16(parsed)([ new Data_Maybe.Just("connection_ack") ]);
                                                                                                                                });
                                                                                                                            });
                                                                                                                        });
                                                                                                                    })))(function () {
                                                                                                                        return discard2(it("executes query via subscribe message")(bind(liftEffect(Test_MockWS.mkMockWS))(function (ws) {
                                                                                                                            var handler = function (v) {
                                                                                                                                return pure1(pure1(Data_Unit.unit));
                                                                                                                            };
                                                                                                                            return discard3(liftEffect(Prospero_GraphQLWS.handleGraphQLWS(testSchema)(runTestAff)(handler)(ws)))(function () {
                                                                                                                                return discard3(liftEffect(Test_MockWS.mockReceive(ws)("{\"type\":\"subscribe\",\"id\":\"1\",\"payload\":{\"query\":\"{ characters { name } }\"}}")))(function () {
                                                                                                                                    return discard3(Effect_Aff.delay(100.0))(function () {
                                                                                                                                        return bind(liftEffect(Test_MockWS.mockSent(ws)))(function (sent) {
                                                                                                                                            return discard3(shouldEqual6(Data_Array.length(sent) >= 1)(true))(function () {
                                                                                                                                                var types = Data_Array.mapMaybe(parseType)(sent);
                                                                                                                                                return discard3(shouldEqual6(elem("next")(types))(true))(function () {
                                                                                                                                                    return shouldEqual6(elem("complete")(types))(true);
                                                                                                                                                });
                                                                                                                                            });
                                                                                                                                        });
                                                                                                                                    });
                                                                                                                                });
                                                                                                                            });
                                                                                                                        })))(function () {
                                                                                                                            return discard2(it("handles subscription field")(bind(liftEffect(Test_MockWS.mkMockWS))(function (ws) {
                                                                                                                                return bind(liftEffect(Effect_Ref["new"](Data_Maybe.Nothing.value)))(function (received) {
                                                                                                                                    var handler = function (info) {
                                                                                                                                        return function __do() {
                                                                                                                                            Effect_Ref.write(new Data_Maybe.Just(info.fieldName))(received)();
                                                                                                                                            return pure1(Data_Unit.unit);
                                                                                                                                        };
                                                                                                                                    };
                                                                                                                                    return bind(liftEffect(Prospero_Subscription.mkEventSource))(function (source) {
                                                                                                                                        var schema = mkSchemaWithSubscriptions(queries)({
                                                                                                                                            newMessage: source
                                                                                                                                        });
                                                                                                                                        return discard3(liftEffect(Prospero_GraphQLWS.handleGraphQLWS(schema)(runTestAff)(handler)(ws)))(function () {
                                                                                                                                            return discard3(liftEffect(Test_MockWS.mockReceive(ws)("{\"type\":\"subscribe\",\"id\":\"sub1\",\"payload\":{\"query\":\"subscription { newMessage { text } }\"}}")))(function () {
                                                                                                                                                return bind(liftEffect(Effect_Ref.read(received)))(function (fieldName) {
                                                                                                                                                    return shouldEqual12(fieldName)(new Data_Maybe.Just("newMessage"));
                                                                                                                                                });
                                                                                                                                            });
                                                                                                                                        });
                                                                                                                                    });
                                                                                                                                });
                                                                                                                            })))(function () {
                                                                                                                                return it("unsubscribes on complete message")(bind(liftEffect(Test_MockWS.mkMockWS))(function (ws) {
                                                                                                                                    return bind(liftEffect(Effect_Ref["new"](false)))(function (unsubbed) {
                                                                                                                                        var handler = function (v) {
                                                                                                                                            return pure1(Effect_Ref.write(true)(unsubbed));
                                                                                                                                        };
                                                                                                                                        return bind(liftEffect(Prospero_Subscription.mkEventSource))(function (source) {
                                                                                                                                            var schema = mkSchemaWithSubscriptions(queries)({
                                                                                                                                                newMessage: source
                                                                                                                                            });
                                                                                                                                            return discard3(liftEffect(Prospero_GraphQLWS.handleGraphQLWS(schema)(runTestAff)(handler)(ws)))(function () {
                                                                                                                                                return discard3(liftEffect(Test_MockWS.mockReceive(ws)("{\"type\":\"subscribe\",\"id\":\"sub1\",\"payload\":{\"query\":\"subscription { newMessage { text } }\"}}")))(function () {
                                                                                                                                                    return discard3(liftEffect(Test_MockWS.mockReceive(ws)("{\"type\":\"complete\",\"id\":\"sub1\"}")))(function () {
                                                                                                                                                        return bind(liftEffect(Effect_Ref.read(unsubbed)))(function (result) {
                                                                                                                                                            return shouldEqual6(result)(true);
                                                                                                                                                        });
                                                                                                                                                    });
                                                                                                                                                });
                                                                                                                                            });
                                                                                                                                        });
                                                                                                                                    });
                                                                                                                                }));
                                                                                                                            });
                                                                                                                        });
                                                                                                                    })))(function () {
                                                                                                                        return discard2(describe("@defer directive")(discard2(it("separates deferred inline fragments")((function () {
                                                                                                                            var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                            return shouldEqual11(Data_Array.length(result.deferred))(1);
                                                                                                                        })()))(function () {
                                                                                                                            return discard2(it("executes immediate part without deferred fields")((function () {
                                                                                                                                var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                                return bind(runTestOm(result.initial))(function (resp) {
                                                                                                                                    return discard3(shouldEqual10(resp.errors)([  ]))(function () {
                                                                                                                                        return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                            characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                                                            })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                                                                            })) ])
                                                                                                                                        })));
                                                                                                                                    });
                                                                                                                                });
                                                                                                                            })()))(function () {
                                                                                                                                return discard2(it("executes deferred patch separately")((function () {
                                                                                                                                    var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                                    var v = Data_Array.head(result.deferred);
                                                                                                                                    if (v instanceof Data_Maybe.Nothing) {
                                                                                                                                        return fail("Expected deferred patch");
                                                                                                                                    };
                                                                                                                                    if (v instanceof Data_Maybe.Just) {
                                                                                                                                        return bind(runTestOm(v.value0.execute))(function (resp) {
                                                                                                                                            return shouldEqual10(resp.errors)([  ]);
                                                                                                                                        });
                                                                                                                                    };
                                                                                                                                    throw new Error("Failed pattern match at Test.Main (line 1254, column 9 - line 1258, column 41): " + [ v.constructor.name ]);
                                                                                                                                })()))(function () {
                                                                                                                                    return it("handles query without @defer normally")((function () {
                                                                                                                                        var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } }")(Data_Map_Internal.empty);
                                                                                                                                        return discard3(shouldEqual11(Data_Array.length(result.deferred))(0))(function () {
                                                                                                                                            return bind(runTestOm(result.initial))(function (resp) {
                                                                                                                                                return shouldEqual10(resp.errors)([  ]);
                                                                                                                                            });
                                                                                                                                        });
                                                                                                                                    })());
                                                                                                                                });
                                                                                                                            });
                                                                                                                        })))(function () {
                                                                                                                            return discard2(describe("File uploads")(it("renders Upload scalar in SDL")((function () {
                                                                                                                                var sdl = Prospero_SDL.toSDL(uploadSchema);
                                                                                                                                return discard3(shouldEqual6(contains("scalar Upload")(sdl))(true))(function () {
                                                                                                                                    return shouldEqual6(contains("uploadFile(file: Upload!): String!")(sdl))(true);
                                                                                                                                });
                                                                                                                            })())))(function () {
                                                                                                                                return discard2(describe("Cache control")(discard2(it("adds cacheControl extension when fields have MaxAge")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_CacheControl.cacheControl(cacheControlSchema.query) ])(cacheControlSchema)("{ posts { title } }")))(function (resp) {
                                                                                                                                    return shouldEqual6(Foreign_Object.member("cacheControl")(resp.extensions))(true);
                                                                                                                                })))(function () {
                                                                                                                                    return discard2(it("computes minimum maxAge across queried fields")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_CacheControl.cacheControl(cacheControlSchema.query) ])(cacheControlSchema)("{ posts { title } }")))(function (resp) {
                                                                                                                                        var v = Foreign_Object.lookup("cacheControl")(resp.extensions);
                                                                                                                                        if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                            return shouldEqual15(Foreign_Object.lookup("maxAge")(v.value0.value0))(new Data_Maybe.Just(new Prospero_ResponseValue.IntValue(60)));
                                                                                                                                        };
                                                                                                                                        return fail("Expected cacheControl object in extensions");
                                                                                                                                    })))(function () {
                                                                                                                                        return discard2(it("sets scope to PRIVATE when field is Private")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_CacheControl.cacheControl(cacheControlSchema.query) ])(cacheControlSchema)("{ me }")))(function (resp) {
                                                                                                                                            var v = Foreign_Object.lookup("cacheControl")(resp.extensions);
                                                                                                                                            if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                return shouldEqual15(Foreign_Object.lookup("scope")(v.value0.value0))(new Data_Maybe.Just(new Prospero_ResponseValue.StringValue("PRIVATE")));
                                                                                                                                            };
                                                                                                                                            return fail("Expected cacheControl object in extensions");
                                                                                                                                        })))(function () {
                                                                                                                                            return it("does not add extension when no cache hints present")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_CacheControl.cacheControl(testSchema.query) ])(testSchema)("{ characters { name } }")))(function (resp) {
                                                                                                                                                return shouldEqual6(Foreign_Object.member("cacheControl")(resp.extensions))(false);
                                                                                                                                            }));
                                                                                                                                        });
                                                                                                                                    });
                                                                                                                                })))(function () {
                                                                                                                                    return discard2(describe("Chainable schema API")(discard2(it("withMutations adds mutation support")((function () {
                                                                                                                                        var schema = withMutations({
                                                                                                                                            greet: pure("hello")
                                                                                                                                        })(mkSchema(queries));
                                                                                                                                        var v = Prospero_Parser.parseOperation("mutation { greet }")(Data_Map_Internal.empty);
                                                                                                                                        if (v instanceof Data_Either.Left) {
                                                                                                                                            return fail(v.value0);
                                                                                                                                        };
                                                                                                                                        if (v instanceof Data_Either.Right) {
                                                                                                                                            return bind(runTestOm(Prospero_RootResolver.executeOperation(schema)(v.value0)))(function (result) {
                                                                                                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                    greet: new Prospero_ResponseValue.StringValue("hello")
                                                                                                                                                })));
                                                                                                                                            });
                                                                                                                                        };
                                                                                                                                        throw new Error("Failed pattern match at Test.Main (line 1298, column 9 - line 1303, column 70): " + [ v.constructor.name ]);
                                                                                                                                    })()))(function () {
                                                                                                                                        return it("withMutations includes mutations in introspection")((function () {
                                                                                                                                            var schema = withMutations({
                                                                                                                                                greet: pure("hello")
                                                                                                                                            })(mkSchema(queries));
                                                                                                                                            return bind(runTestOm(Prospero_RootResolver.executeQuery(schema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("mutationType")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                                                                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                    "__schema": new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                        mutationType: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                            name: new Prospero_ResponseValue.StringValue("Mutation")
                                                                                                                                                        }))
                                                                                                                                                    }))
                                                                                                                                                })));
                                                                                                                                            });
                                                                                                                                        })());
                                                                                                                                    })))(function () {
                                                                                                                                        return discard2(describe("Convenience wrappers")(discard2(it("maxCostFor takes a schema instead of GqlType")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_Wrapper.maxCostFor(costSchema)(5) ])(costSchema)("{ users { name posts { title } } }")))(function (resp) {
                                                                                                                                            return discard3(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                                                                                return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                                                                            });
                                                                                                                                        })))(function () {
                                                                                                                                            return it("cacheControlFor takes a schema instead of GqlType")(bind(runTestOm(Prospero_Http.queryWith([ Prospero_CacheControl.cacheControlFor(cacheControlSchema) ])(cacheControlSchema)("{ posts { title } }")))(function (resp) {
                                                                                                                                                return shouldEqual6(Foreign_Object.member("cacheControl")(resp.extensions))(true);
                                                                                                                                            }));
                                                                                                                                        })))(function () {
                                                                                                                                            return discard2(describe("Apollo Federation")(discard2(it("renders @key in SDL")((function () {
                                                                                                                                                var sdl = Prospero_SDL.toSDL(federatedSchema);
                                                                                                                                                return shouldEqual6(contains("@key(fields: \"upc\")")(sdl))(true);
                                                                                                                                            })()))(function () {
                                                                                                                                                return discard2(it("federationSDL includes extend schema directive")((function () {
                                                                                                                                                    var sdl = Prospero_SDL.federationSDL(federatedSchema);
                                                                                                                                                    return discard3(shouldEqual6(contains("extend schema @link")(sdl))(true))(function () {
                                                                                                                                                        return shouldEqual6(contains("@key(fields: \"upc\")")(sdl))(true);
                                                                                                                                                    });
                                                                                                                                                })()))(function () {
                                                                                                                                                    return discard2(it("_service returns federation SDL")(bind(runTestOm(Prospero_Http.query(federatedSchema)("{ _service { sdl } }")))(function (resp) {
                                                                                                                                                        if (resp.data instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                            var v = Foreign_Object.lookup("_service")(resp.data.value0);
                                                                                                                                                            if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                                var v1 = Foreign_Object.lookup("sdl")(v.value0.value0);
                                                                                                                                                                if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.StringValue) {
                                                                                                                                                                    return discard3(shouldEqual6(contains("extend schema @link")(v1.value0.value0))(true))(function () {
                                                                                                                                                                        return shouldEqual6(contains("@key(fields: \"upc\")")(v1.value0.value0))(true);
                                                                                                                                                                    });
                                                                                                                                                                };
                                                                                                                                                                return fail("expected sdl string");
                                                                                                                                                            };
                                                                                                                                                            return fail("expected _service object");
                                                                                                                                                        };
                                                                                                                                                        return fail("expected data object");
                                                                                                                                                    })))(function () {
                                                                                                                                                        return discard2(it("_entities resolves entities by __typename and key")(bind(runTestOm(Prospero_Http.queryWith([  ])(federatedSchema)("query($reps: [_Any!]!) { _entities(representations: $reps) { ... on Product { upc name price } } }")))(function () {
                                                                                                                                                            return pure2(Data_Unit.unit);
                                                                                                                                                        })))(function () {
                                                                                                                                                            return discard2(it("_entities returns null for unknown typename")(bind(runTestOm(Prospero_RootResolver.executeQuery(federatedSchema)([ Prospero_Execution.fieldWithArgs("_entities")(Data_Map_Internal.singleton("representations")(new Prospero_InputValue.InputList([ new Prospero_InputValue.InputObject(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_InputValue.InputString("Unknown")), new Data_Tuple.Tuple("id", new Prospero_InputValue.InputString("1")) ])) ])))([  ]) ])))(function (result) {
                                                                                                                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                    "_entities": new Prospero_ResponseValue.ListValue([ Prospero_ResponseValue.NullValue.value ])
                                                                                                                                                                })));
                                                                                                                                                            })))(function () {
                                                                                                                                                                return discard2(it("_entities resolves a known entity")(bind(runTestOm(Prospero_RootResolver.executeQuery(federatedSchema)([ Prospero_Execution.fieldWithArgs("_entities")(Data_Map_Internal.singleton("representations")(new Prospero_InputValue.InputList([ new Prospero_InputValue.InputObject(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_InputValue.InputString("Product")), new Data_Tuple.Tuple("upc", new Prospero_InputValue.InputString("xyz")) ])) ])))([ Prospero_Execution.field("upc")([  ]), Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                                                                                                                    return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                        "_entities": new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                            upc: new Prospero_ResponseValue.StringValue("xyz"),
                                                                                                                                                                            name: new Prospero_ResponseValue.StringValue("Widget")
                                                                                                                                                                        })) ])
                                                                                                                                                                    })));
                                                                                                                                                                })))(function () {
                                                                                                                                                                    return it("_entities preserves order")(bind(runTestOm(Prospero_RootResolver.executeQuery(federatedSchema)([ Prospero_Execution.fieldWithArgs("_entities")(Data_Map_Internal.singleton("representations")(new Prospero_InputValue.InputList([ new Prospero_InputValue.InputObject(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_InputValue.InputString("Unknown")), new Data_Tuple.Tuple("id", new Prospero_InputValue.InputString("1")) ])), new Prospero_InputValue.InputObject(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_InputValue.InputString("Product")), new Data_Tuple.Tuple("upc", new Prospero_InputValue.InputString("abc")) ])), new Prospero_InputValue.InputObject(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_InputValue.InputString("Unknown")), new Data_Tuple.Tuple("id", new Prospero_InputValue.InputString("2")) ])) ])))([ Prospero_Execution.field("upc")([  ]), Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                                                                                                                        if (result instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                                            var v = Foreign_Object.lookup("_entities")(result.value0);
                                                                                                                                                                            if (v instanceof Data_Maybe.Just && v.value0 instanceof Prospero_ResponseValue.ListValue) {
                                                                                                                                                                                return discard3(shouldEqual11(Data_Array.length(v.value0.value0))(3))(function () {
                                                                                                                                                                                    return discard3(shouldEqual15(Data_Array.index(v.value0.value0)(0))(new Data_Maybe.Just(Prospero_ResponseValue.NullValue.value)))(function () {
                                                                                                                                                                                        return discard3((function () {
                                                                                                                                                                                            var v1 = Data_Array.index(v.value0.value0)(1);
                                                                                                                                                                                            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                                                                return shouldEqual15(Foreign_Object.lookup("upc")(v1.value0.value0))(new Data_Maybe.Just(new Prospero_ResponseValue.StringValue("abc")));
                                                                                                                                                                                            };
                                                                                                                                                                                            return fail("expected product object");
                                                                                                                                                                                        })())(function () {
                                                                                                                                                                                            return shouldEqual15(Data_Array.index(v.value0.value0)(2))(new Data_Maybe.Just(Prospero_ResponseValue.NullValue.value));
                                                                                                                                                                                        });
                                                                                                                                                                                    });
                                                                                                                                                                                });
                                                                                                                                                                            };
                                                                                                                                                                            return fail("expected _entities list");
                                                                                                                                                                        };
                                                                                                                                                                        return fail("expected result object");
                                                                                                                                                                    }));
                                                                                                                                                                });
                                                                                                                                                            });
                                                                                                                                                        });
                                                                                                                                                    });
                                                                                                                                                });
                                                                                                                                            })))(function () {
                                                                                                                                                return discard2(describe("Named records (zero-boilerplate types)")(discard2(it("Name gives a record type a GraphQL name in SDL")((function () {
                                                                                                                                                    var sdl = Prospero_SDL.toSDL(namedRecordSchema);
                                                                                                                                                    return shouldEqual6(contains("type Author")(sdl))(true);
                                                                                                                                                })()))(function () {
                                                                                                                                                    return it("Named record fields are queryable")(bind(runTestOm(Prospero_Http.query(namedRecordSchema)("{ author { name age } }")))(function (resp) {
                                                                                                                                                        return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                            author: new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                age: new Prospero_ResponseValue.IntValue(42),
                                                                                                                                                                name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                                                                                            }))
                                                                                                                                                        })));
                                                                                                                                                    }));
                                                                                                                                                })))(function () {
                                                                                                                                                    return discard2(describe("Field renaming")(discard2(it("Named overrides field name in SDL")((function () {
                                                                                                                                                        var sdl = Prospero_SDL.toSDL(renamedSchema);
                                                                                                                                                        return discard3(shouldEqual6(contains("display_name")(sdl))(true))(function () {
                                                                                                                                                            return shouldEqual6(contains("displayName")(sdl))(false);
                                                                                                                                                        });
                                                                                                                                                    })()))(function () {
                                                                                                                                                        return it("Named field is queryable by renamed name")(bind(runTestOm(Prospero_Http.query(renamedSchema)("{ display_name }")))(function (resp) {
                                                                                                                                                            return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                display_name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                                                                            })));
                                                                                                                                                        }));
                                                                                                                                                    })))(function () {
                                                                                                                                                        return discard2(describe("Error customization")(discard2(it("mkErrorWithCode includes code extension")((function () {
                                                                                                                                                            var err = Prospero_GraphQLError.mkErrorWithCode("not found")("NOT_FOUND");
                                                                                                                                                            return discard3(shouldEqual2(err.message)("not found"))(function () {
                                                                                                                                                                return shouldEqual15(Foreign_Object.lookup("code")(err.extensions))(new Data_Maybe.Just(new Prospero_ResponseValue.StringValue("NOT_FOUND")));
                                                                                                                                                            });
                                                                                                                                                        })()))(function () {
                                                                                                                                                            return it("mkErrorWithExtensions includes custom extensions")((function () {
                                                                                                                                                                var exts = fromHomogeneous({
                                                                                                                                                                    retryAfter: new Prospero_ResponseValue.IntValue(30)
                                                                                                                                                                });
                                                                                                                                                                var err = Prospero_GraphQLError.mkErrorWithExtensions("rate limited")(exts);
                                                                                                                                                                return discard3(shouldEqual2(err.message)("rate limited"))(function () {
                                                                                                                                                                    return shouldEqual15(Foreign_Object.lookup("retryAfter")(err.extensions))(new Data_Maybe.Just(new Prospero_ResponseValue.IntValue(30)));
                                                                                                                                                                });
                                                                                                                                                            })());
                                                                                                                                                        })))(function () {
                                                                                                                                                            return discard2(describe("Field exclusion")(discard2(it("Excluded field is omitted from SDL")((function () {
                                                                                                                                                                var sdl = Prospero_SDL.toSDL(excludedSchema);
                                                                                                                                                                return discard3(shouldEqual6(contains("visible")(sdl))(true))(function () {
                                                                                                                                                                    return shouldEqual6(contains("secret")(sdl))(false);
                                                                                                                                                                });
                                                                                                                                                            })()))(function () {
                                                                                                                                                                return it("Excluded field is not queryable")(bind(runTestOm(Prospero_Http.query(excludedSchema)("{ visible }")))(function (resp) {
                                                                                                                                                                    return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                        visible: new Prospero_ResponseValue.StringValue("hello")
                                                                                                                                                                    })));
                                                                                                                                                                }));
                                                                                                                                                            })))(function () {
                                                                                                                                                                return discard2(describe("Introspection toggle")(discard2(it("disables introspection with mkSchema'")(bind(runTestOm(Prospero_Http.query(noIntrospectionSchema)("{ __schema { queryType { name } } }")))(function (resp) {
                                                                                                                                                                    return discard3(shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                        "__schema": Prospero_ResponseValue.NullValue.value
                                                                                                                                                                    }))))(function () {
                                                                                                                                                                        return shouldEqual10(resp.errors)([  ]);
                                                                                                                                                                    });
                                                                                                                                                                })))(function () {
                                                                                                                                                                    return it("still resolves normal fields without introspection")(bind(runTestOm(Prospero_Http.query(noIntrospectionSchema)("{ characters { name } }")))(function (resp) {
                                                                                                                                                                        return discard3(shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                            characters: new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                                name: new Prospero_ResponseValue.StringValue("Alice")
                                                                                                                                                                            })), new Prospero_ResponseValue.ObjectValue(fromHomogeneous({
                                                                                                                                                                                name: new Prospero_ResponseValue.StringValue("Bob")
                                                                                                                                                                            })) ])
                                                                                                                                                                        }))))(function () {
                                                                                                                                                                            return shouldEqual10(resp.errors)([  ]);
                                                                                                                                                                        });
                                                                                                                                                                    }));
                                                                                                                                                                })))(function () {
                                                                                                                                                                    return discard2(describe("Relay connections")(discard2(it("renders PageInfo in SDL")((function () {
                                                                                                                                                                        var sdl = Prospero_SDL.toSDL(relaySchema);
                                                                                                                                                                        return discard3(shouldEqual6(contains("type PageInfo")(sdl))(true))(function () {
                                                                                                                                                                            return discard3(shouldEqual6(contains("hasNextPage")(sdl))(true))(function () {
                                                                                                                                                                                return discard3(shouldEqual6(contains("hasPreviousPage")(sdl))(true))(function () {
                                                                                                                                                                                    return discard3(shouldEqual6(contains("startCursor")(sdl))(true))(function () {
                                                                                                                                                                                        return shouldEqual6(contains("endCursor")(sdl))(true);
                                                                                                                                                                                    });
                                                                                                                                                                                });
                                                                                                                                                                            });
                                                                                                                                                                        });
                                                                                                                                                                    })()))(function () {
                                                                                                                                                                        return discard2(it("renders Edge fields in SDL")((function () {
                                                                                                                                                                            var sdl = Prospero_SDL.toSDL(relaySchema);
                                                                                                                                                                            return discard3(shouldEqual6(contains("cursor: String!")(sdl))(true))(function () {
                                                                                                                                                                                return shouldEqual6(contains("node")(sdl))(true);
                                                                                                                                                                            });
                                                                                                                                                                        })()))(function () {
                                                                                                                                                                            return discard2(it("renders Connection fields in SDL")((function () {
                                                                                                                                                                                var sdl = Prospero_SDL.toSDL(relaySchema);
                                                                                                                                                                                return discard3(shouldEqual6(contains("edges")(sdl))(true))(function () {
                                                                                                                                                                                    return discard3(shouldEqual6(contains("pageInfo")(sdl))(true))(function () {
                                                                                                                                                                                        return shouldEqual6(contains("totalCount")(sdl))(true);
                                                                                                                                                                                    });
                                                                                                                                                                                });
                                                                                                                                                                            })()))(function () {
                                                                                                                                                                                return discard2(it("connectionFromArray returns correct first page")((function () {
                                                                                                                                                                                    var conn = Prospero_Relay.connectionFromArray([ "a", "b", "c", "d", "e" ])({
                                                                                                                                                                                        first: new Data_Maybe.Just(2),
                                                                                                                                                                                        after: Data_Maybe.Nothing.value,
                                                                                                                                                                                        last: Data_Maybe.Nothing.value,
                                                                                                                                                                                        before: Data_Maybe.Nothing.value
                                                                                                                                                                                    });
                                                                                                                                                                                    return discard3(shouldEqual11(Data_Array.length(conn.edges))(2))(function () {
                                                                                                                                                                                        return discard3(shouldEqual6(conn.pageInfo.hasNextPage)(true))(function () {
                                                                                                                                                                                            return shouldEqual6(conn.pageInfo.hasPreviousPage)(false);
                                                                                                                                                                                        });
                                                                                                                                                                                    });
                                                                                                                                                                                })()))(function () {
                                                                                                                                                                                    return discard2(it("connectionFromArray handles after cursor")((function () {
                                                                                                                                                                                        var conn = Prospero_Relay.connectionFromArray([ "a", "b", "c", "d", "e" ])({
                                                                                                                                                                                            first: new Data_Maybe.Just(2),
                                                                                                                                                                                            after: new Data_Maybe.Just("cursor:1"),
                                                                                                                                                                                            last: Data_Maybe.Nothing.value,
                                                                                                                                                                                            before: Data_Maybe.Nothing.value
                                                                                                                                                                                        });
                                                                                                                                                                                        return discard3(shouldEqual11(Data_Array.length(conn.edges))(2))(function () {
                                                                                                                                                                                            return discard3(shouldEqual6(conn.pageInfo.hasNextPage)(true))(function () {
                                                                                                                                                                                                return discard3(shouldEqual6(conn.pageInfo.hasPreviousPage)(true))(function () {
                                                                                                                                                                                                    var v = Data_Array.head(conn.edges);
                                                                                                                                                                                                    if (v instanceof Data_Maybe.Just) {
                                                                                                                                                                                                        return shouldEqual2(v.value0.node)("c");
                                                                                                                                                                                                    };
                                                                                                                                                                                                    return fail("expected edge");
                                                                                                                                                                                                });
                                                                                                                                                                                            });
                                                                                                                                                                                        });
                                                                                                                                                                                    })()))(function () {
                                                                                                                                                                                        return discard2(it("connectionFromArray returns last page")((function () {
                                                                                                                                                                                            var conn = Prospero_Relay.connectionFromArray([ "a", "b", "c" ])({
                                                                                                                                                                                                first: Data_Maybe.Nothing.value,
                                                                                                                                                                                                after: Data_Maybe.Nothing.value,
                                                                                                                                                                                                last: new Data_Maybe.Just(2),
                                                                                                                                                                                                before: Data_Maybe.Nothing.value
                                                                                                                                                                                            });
                                                                                                                                                                                            return discard3(shouldEqual11(Data_Array.length(conn.edges))(2))(function () {
                                                                                                                                                                                                return discard3(shouldEqual6(conn.pageInfo.hasNextPage)(false))(function () {
                                                                                                                                                                                                    return shouldEqual6(conn.pageInfo.hasPreviousPage)(true);
                                                                                                                                                                                                });
                                                                                                                                                                                            });
                                                                                                                                                                                        })()))(function () {
                                                                                                                                                                                            return discard2(it("emptyConnection has no edges")(discard3(shouldEqual11(Data_Array.length(Prospero_Relay.emptyConnection.edges))(0))(function () {
                                                                                                                                                                                                return discard3(shouldEqual17(Prospero_Relay.emptyConnection.totalCount)(new Data_Maybe.Just(0)))(function () {
                                                                                                                                                                                                    return discard3(shouldEqual6(Prospero_Relay.emptyConnection.pageInfo.hasNextPage)(false))(function () {
                                                                                                                                                                                                        return shouldEqual6(Prospero_Relay.emptyConnection.pageInfo.hasPreviousPage)(false);
                                                                                                                                                                                                    });
                                                                                                                                                                                                });
                                                                                                                                                                                            })))(function () {
                                                                                                                                                                                                return it("resolves connection query")(bind(runTestOm(Prospero_Http.query(relaySchema)("{ users { edges { node { name } cursor } pageInfo { hasNextPage hasPreviousPage } totalCount } }")))(function (resp) {
                                                                                                                                                                                                    return shouldEqual10(resp.errors)([  ]);
                                                                                                                                                                                                }));
                                                                                                                                                                                            });
                                                                                                                                                                                        });
                                                                                                                                                                                    });
                                                                                                                                                                                });
                                                                                                                                                                            });
                                                                                                                                                                        });
                                                                                                                                                                    })))(function () {
                                                                                                                                                                        return discard2(describe("@defer incremental delivery")(discard2(it("initial response includes hasNext when deferred")((function () {
                                                                                                                                                                            var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                                                                            return shouldEqual6(result.hasDeferred)(true);
                                                                                                                                                                        })()))(function () {
                                                                                                                                                                            return discard2(it("initial response has hasNext false when no defer")((function () {
                                                                                                                                                                                var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } }")(Data_Map_Internal.empty);
                                                                                                                                                                                return shouldEqual6(result.hasDeferred)(false);
                                                                                                                                                                            })()))(function () {
                                                                                                                                                                                return discard2(it("encodeInitialResponse adds hasNext field")(bind(runTestOm((function () {
                                                                                                                                                                                    var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                                                                                    return bind1(result.initial)(function (initial) {
                                                                                                                                                                                        return pure(Prospero_Defer.encodeInitialResponse(initial)(result.hasDeferred));
                                                                                                                                                                                    });
                                                                                                                                                                                })()))(function (resp) {
                                                                                                                                                                                    if (resp instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                                                        return shouldEqual15(Foreign_Object.lookup("hasNext")(resp.value0))(new Data_Maybe.Just(new Prospero_ResponseValue.BooleanValue(true)));
                                                                                                                                                                                    };
                                                                                                                                                                                    return fail("Expected object");
                                                                                                                                                                                })))(function () {
                                                                                                                                                                                    return discard2(it("encodePatchResponse includes incremental array")((function () {
                                                                                                                                                                                        var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer(label: \"details\") { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                                                                                        var v = Data_Array.head(result.deferred);
                                                                                                                                                                                        if (v instanceof Data_Maybe.Nothing) {
                                                                                                                                                                                            return fail("Expected deferred patch");
                                                                                                                                                                                        };
                                                                                                                                                                                        if (v instanceof Data_Maybe.Just) {
                                                                                                                                                                                            return bind(runTestOm(v.value0.execute))(function (resp) {
                                                                                                                                                                                                var encoded = Prospero_Defer.encodePatchResponse(resp)(v.value0.label)(v.value0.path)(false);
                                                                                                                                                                                                if (encoded instanceof Prospero_ResponseValue.ObjectValue) {
                                                                                                                                                                                                    return discard3(shouldEqual6(Foreign_Object.member("incremental")(encoded.value0))(true))(function () {
                                                                                                                                                                                                        return shouldEqual15(Foreign_Object.lookup("hasNext")(encoded.value0))(new Data_Maybe.Just(new Prospero_ResponseValue.BooleanValue(false)));
                                                                                                                                                                                                    });
                                                                                                                                                                                                };
                                                                                                                                                                                                return fail("Expected object");
                                                                                                                                                                                            });
                                                                                                                                                                                        };
                                                                                                                                                                                        throw new Error("Failed pattern match at Test.Main (line 1561, column 9 - line 1570, column 42): " + [ v.constructor.name ]);
                                                                                                                                                                                    })()))(function () {
                                                                                                                                                                                        return it("deferred patches carry labels")((function () {
                                                                                                                                                                                            var result = Prospero_Defer.executeWithDefer(testSchema)("{ characters { name } ... @defer(label: \"details\") { characters { name age } } }")(Data_Map_Internal.empty);
                                                                                                                                                                                            var v = Data_Array.head(result.deferred);
                                                                                                                                                                                            if (v instanceof Data_Maybe.Nothing) {
                                                                                                                                                                                                return fail("Expected deferred patch");
                                                                                                                                                                                            };
                                                                                                                                                                                            if (v instanceof Data_Maybe.Just) {
                                                                                                                                                                                                return shouldEqual12(v.value0.label)(new Data_Maybe.Just("details"));
                                                                                                                                                                                            };
                                                                                                                                                                                            throw new Error("Failed pattern match at Test.Main (line 1574, column 9 - line 1576, column 65): " + [ v.constructor.name ]);
                                                                                                                                                                                        })());
                                                                                                                                                                                    });
                                                                                                                                                                                });
                                                                                                                                                                            });
                                                                                                                                                                        })))(function () {
                                                                                                                                                                            return discard2(describe("Custom directives")(discard2(it("withDirectives adds custom directive to introspection")((function () {
                                                                                                                                                                                var schema = Prospero_Directive.withDirectives([ uppercaseDirective ])(mkSchema(queries));
                                                                                                                                                                                return bind(runTestOm(Prospero_Http.query(schema)("{ __schema { directives { name } } }")))(function (resp) {
                                                                                                                                                                                    var names = extractDirectiveNames(resp.data);
                                                                                                                                                                                    return shouldEqual6(elem("uppercase")(names))(true);
                                                                                                                                                                                });
                                                                                                                                                                            })()))(function () {
                                                                                                                                                                                return discard2(it("withDirectives preserves builtin directives")((function () {
                                                                                                                                                                                    var schema = Prospero_Directive.withDirectives([ uppercaseDirective ])(mkSchema(queries));
                                                                                                                                                                                    return bind(runTestOm(Prospero_Http.query(schema)("{ __schema { directives { name } } }")))(function (resp) {
                                                                                                                                                                                        var names = extractDirectiveNames(resp.data);
                                                                                                                                                                                        return discard3(shouldEqual6(elem("skip")(names))(true))(function () {
                                                                                                                                                                                            return shouldEqual6(elem("include")(names))(true);
                                                                                                                                                                                        });
                                                                                                                                                                                    });
                                                                                                                                                                                })()))(function () {
                                                                                                                                                                                    return it("withDirectives includes directive locations")((function () {
                                                                                                                                                                                        var schema = Prospero_Directive.withDirectives([ uppercaseDirective ])(mkSchema(queries));
                                                                                                                                                                                        return bind(runTestOm(Prospero_Http.query(schema)("{ __schema { directives { name locations } } }")))(function (resp) {
                                                                                                                                                                                            return shouldEqual10(resp.errors)([  ]);
                                                                                                                                                                                        });
                                                                                                                                                                                    })());
                                                                                                                                                                                });
                                                                                                                                                                            })))(function () {
                                                                                                                                                                                return discard2(describe("Client")(discard2(it("selects scalar fields")(shouldEqual2(select1)("{ name age }")))(function () {
                                                                                                                                                                                    return discard2(it("selects a single scalar field")(shouldEqual2(select2)("{ name }")))(function () {
                                                                                                                                                                                        return discard2(it("selects with comma separators")(shouldEqual2(select3)("{ name age }")))(function () {
                                                                                                                                                                                            return discard2(it("handles extra whitespace")(shouldEqual2(select4)("{ name age }")))(function () {
                                                                                                                                                                                                return discard2(it("selects nested object fields")(shouldEqual2(select5)("{ members { name age } }")))(function () {
                                                                                                                                                                                                    return discard2(it("selects nested with partial fields")(shouldEqual2(select6)("{ name members { name } }")))(function () {
                                                                                                                                                                                                        return discard2(it("withArgs prepends arguments")((function () {
                                                                                                                                                                                                            var v = withArgs({
                                                                                                                                                                                                                name: "Alice"
                                                                                                                                                                                                            })(select2);
                                                                                                                                                                                                            return shouldEqual2(v)("(name: \"Alice\") { name }");
                                                                                                                                                                                                        })()))(function () {
                                                                                                                                                                                                            return discard2(it("builds query for root query type")(shouldEqual2(query1)("{ characters { name age } }")))(function () {
                                                                                                                                                                                                                return discard2(it("builds query for function-typed field")(shouldEqual2(query2)("{ character { name } }")))(function () {
                                                                                                                                                                                                                    return discard2(it("builds query for scalar root field")(shouldEqual2(query3)("{ hello }")))(function () {
                                                                                                                                                                                                                        return discard2(it("runs query against server")(bind(liftEffect(startTestServer))(function (server) {
                                                                                                                                                                                                                            return bind(listen({
                                                                                                                                                                                                                                port: 0
                                                                                                                                                                                                                            })(server))(function (address) {
                                                                                                                                                                                                                                return bind(runSelection(address + "/graphql")(query3))(function (result) {
                                                                                                                                                                                                                                    return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                                                                                                                                                                                                                                        return shouldEqual2(result.hello)("world");
                                                                                                                                                                                                                                    });
                                                                                                                                                                                                                                });
                                                                                                                                                                                                                            });
                                                                                                                                                                                                                        })))(function () {
                                                                                                                                                                                                                            return it("runs nested query against server")(bind(liftEffect(startTestServer))(function (server) {
                                                                                                                                                                                                                                return bind(listen({
                                                                                                                                                                                                                                    port: 0
                                                                                                                                                                                                                                })(server))(function (address) {
                                                                                                                                                                                                                                    return bind(runSelection1(address + "/graphql")(query1))(function (result) {
                                                                                                                                                                                                                                        return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                                                                                                                                                                                                                                            return shouldEqual18(result.characters)([ {
                                                                                                                                                                                                                                                name: "Alice",
                                                                                                                                                                                                                                                age: 30
                                                                                                                                                                                                                                            }, {
                                                                                                                                                                                                                                                name: "Bob",
                                                                                                                                                                                                                                                age: 25
                                                                                                                                                                                                                                            } ]);
                                                                                                                                                                                                                                        });
                                                                                                                                                                                                                                    });
                                                                                                                                                                                                                                });
                                                                                                                                                                                                                            }));
                                                                                                                                                                                                                        });
                                                                                                                                                                                                                    });
                                                                                                                                                                                                                });
                                                                                                                                                                                                            });
                                                                                                                                                                                                        });
                                                                                                                                                                                                    });
                                                                                                                                                                                                });
                                                                                                                                                                                            });
                                                                                                                                                                                        });
                                                                                                                                                                                    });
                                                                                                                                                                                })))(function () {
                                                                                                                                                                                    return Test_Server.serverSpec;
                                                                                                                                                                                });
                                                                                                                                                                            });
                                                                                                                                                                        });
                                                                                                                                                                    });
                                                                                                                                                                });
                                                                                                                                                            });
                                                                                                                                                        });
                                                                                                                                                    });
                                                                                                                                                });
                                                                                                                                            });
                                                                                                                                        });
                                                                                                                                    });
                                                                                                                                });
                                                                                                                            });
                                                                                                                        });
                                                                                                                    });
                                                                                                                });
                                                                                                            });
                                                                                                        });
                                                                                                    });
                                                                                                });
                                                                                            });
                                                                                        });
                                                                                    });
                                                                                });
                                                                            });
                                                                        });
                                                                    });
                                                                });
                                                            });
                                                        });
                                                    });
                                                });
                                            });
                                        });
                                    });
                                });
                            });
                        });
                    });
                });
            });
        });
    });
}))));
export {
    Character,
    alice,
    bob,
    NewHope,
    Empire,
    Jedi,
    AsHuman,
    AsDroid,
    queries,
    testSchema,
    enumSchema,
    unionSchema,
    testResolve,
    main,
    Team,
    Node,
    DateTime,
    idSchema,
    nodeSchema,
    dateSchema,
    noIntrospectionSchema,
    Profile,
    profileSchema,
    CostPost,
    CostUser,
    costSchema,
    CreateUserInput,
    inputObjectSchema,
    Message,
    subscriptionSchema,
    CachedPost,
    cacheControlSchema,
    uploadSchema,
    Product,
    federatedSchema,
    namedRecordSchema,
    excludedSchema,
    renamedSchema,
    dummyType,
    contains,
    expectedSDL,
    extractTypeNames,
    extractDirectiveNames,
    runTestOm,
    runTestAff,
    RelayUser,
    relaySchema,
    uppercaseDirective,
    parseType,
    serverQueries,
    startTestServer,
    newtypeCharacter_,
    isGqlObject$34Character$34Cha,
    genericEpisode_,
    eqEpisode,
    showEpisode,
    fromInputValueEpisode,
    isGqlEnum$34Episode$34Episode,
    genericSearchResult_,
    isGqlUnion$34SearchResult$34S,
    newtypeTeam_,
    isGqlObject$34Team$34Team,
    newtypeNode_,
    isGqlInterface$34Node$34Node,
    newtypeDateTime_,
    isGqlScalar$34DateTime$34Date,
    newtypeProfile_,
    isGqlObject$34Profile$34Profi,
    newtypeCostPost_,
    isGqlObject$34CostPost$34Cost,
    newtypeCostUser_,
    isGqlObject$34CostUser$34Cost,
    newtypeCreateUserInput_,
    isGqlInputObject$34CreateUs,
    fromInputValueCreateUserI,
    newtypeMessage_,
    isGqlObject$34Message$34Messa,
    newtypeCachedPost_,
    isGqlObject$34CachedPost$34Ca,
    newtypeProduct_,
    isGqlObject$34Product$34Produ,
    newtypeRelayUser_,
    isGqlObject$34RelayUser$34Rel
};
