import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Reader_Class from "../Control.Monad.Reader.Class/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Array_NonEmpty_Internal from "../Data.Array.NonEmpty.Internal/index.js";
import * as Data_Eq from "../Data.Eq/index.js";
import * as Data_Function from "../Data.Function/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_Identity from "../Data.Identity/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Newtype from "../Data.Newtype/index.js";
import * as Data_Semigroup from "../Data.Semigroup/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_String_CodeUnits from "../Data.String.CodeUnits/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Data_Variant from "../Data.Variant/index.js";
import * as Data_Variant_Internal from "../Data.Variant.Internal/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Heterogeneous_Mapping from "../Heterogeneous.Mapping/index.js";
import * as Prospero_Client from "../Prospero.Client/index.js";
import * as Prospero_Client_GqlUnion from "../Prospero.Client.GqlUnion/index.js";
import * as Prospero_Fastify from "../Prospero.Fastify/index.js";
import * as Prospero_InputValue from "../Prospero.InputValue/index.js";
import * as Prospero_Metadata from "../Prospero.Metadata/index.js";
import * as Prospero_Om from "../Prospero.Om/index.js";
import * as Prospero_RootResolver from "../Prospero.RootResolver/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Prospero_Subscription from "../Prospero.Subscription/index.js";
import * as Prospero_VariantHelper from "../Prospero.VariantHelper/index.js";
import * as Record_Studio_Keys from "../Record.Studio.Keys/index.js";
import * as Ref_Lifted from "../Ref.Lifted/index.js";
import * as Test_Example_Types from "../Test.Example.Types/index.js";
import * as Test_Spec from "../Test.Spec/index.js";
import * as Test_Spec_Assertions from "../Test.Spec.Assertions/index.js";
import * as Type_Proxy from "../Type.Proxy/index.js";
import * as Yoga_Fastify_Fastify from "../Yoga.Fastify.Fastify/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
import * as Yoga_Om_Layer from "../Yoga.Om.Layer/index.js";
import * as Yoga_Pino from "../Yoga.Pino/index.js";
import * as Yoga_PinoOm from "../Yoga.PinoOm/index.js";
var mapFlipped = /* #__PURE__ */ Data_Functor.mapFlipped(Yoga_Om.functorOm);
var $$new = /* #__PURE__ */ Ref_Lifted["new"](Yoga_Om.monadEffectOm);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit);
var discard1 = /* #__PURE__ */ discard(Effect_Aff.bindAff);
var error = /* #__PURE__ */ Yoga_Pino.error(Effect_Aff.monadEffectAff);
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var bind = /* #__PURE__ */ Control_Bind.bind(Yoga_Om.bindOm);
var asks = /* #__PURE__ */ Control_Monad_Reader_Class.asks(Yoga_Om.monadAskOm);
var toOm = /* #__PURE__ */ Yoga_Om.toOm(Yoga_Om.toOmAff);
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var map = /* #__PURE__ */ Data_Functor.map(Data_Functor.functorArray);
var ask = /* #__PURE__ */ Control_Monad_Reader_Class.ask(Yoga_Om.monadAskOm);
var map1 = /* #__PURE__ */ Data_Functor.map(Data_Maybe.functorMaybe);
var discard2 = /* #__PURE__ */ discard(Yoga_Om.bindOm);
var logInfo = /* #__PURE__ */ Yoga_PinoOm.logInfo();
var mapFlipped1 = /* #__PURE__ */ Data_Functor.mapFlipped(Data_Functor.functorArray);
var un = /* #__PURE__ */ Data_Newtype.un();
var inj = /* #__PURE__ */ Data_Variant.inj();
var UserIsSymbol = {
    reflectSymbol: function () {
        return "User";
    }
};
var inj1 = /* #__PURE__ */ inj(UserIsSymbol);
var PostIsSymbol = {
    reflectSymbol: function () {
        return "Post";
    }
};
var inj2 = /* #__PURE__ */ inj(PostIsSymbol);
var append = /* #__PURE__ */ Data_Semigroup.append(Data_Semigroup.semigroupArray);
var emit = /* #__PURE__ */ Prospero_Subscription.emit(Yoga_Om.monadEffectOm);
var gqlSchemaRecordGqlNonNull = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordGqlNonNull();
var gqlSchemaOm = /* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaStringGqlNonNull);
var helloIsSymbol = {
    reflectSymbol: function () {
        return "hello";
    }
};
var authorIsSymbol = {
    reflectSymbol: function () {
        return "author";
    }
};
var gqlSchema = /* #__PURE__ */ Prospero_Schema.gqlSchema();
var StringIsSymbol = {
    reflectSymbol: function () {
        return "String";
    }
};
var gqlSchema1 = /* #__PURE__ */ gqlSchema(StringIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindScalarGqlN(StringIsSymbol)()(Prospero_Schema.scalarToResponseValueStri));
var nameIsSymbol = {
    reflectSymbol: function () {
        return "name";
    }
};
var gqlSchemaFieldsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(nameIsSymbol)(gqlSchema1)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded);
var titleIsSymbol = {
    reflectSymbol: function () {
        return "title";
    }
};
var gqlSchemaGqlObject_Record = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlObject_Record(PostIsSymbol)()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(authorIsSymbol)(gqlSchema1)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ gqlSchemaFieldsCons(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(titleIsSymbol)(gqlSchema1)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()());
var searchIsSymbol = {
    reflectSymbol: function () {
        return "search";
    }
};
var gqlSchemaRecordFunction = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordFunction();
var termIsSymbol = {
    reflectSymbol: function () {
        return "term";
    }
};
var gqlSchemaArgsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(termIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Metadata.hasGqlDefaultValue)(Prospero_Schema.gqlSchemaArgsNil);
var ageIsSymbol = {
    reflectSymbol: function () {
        return "age";
    }
};
var IntIsSymbol = {
    reflectSymbol: function () {
        return "Int";
    }
};
var emailIsSymbol = {
    reflectSymbol: function () {
        return "email";
    }
};
var RoleIsSymbol = {
    reflectSymbol: function () {
        return "Role";
    }
};
var AdminIsSymbol = {
    reflectSymbol: function () {
        return "Admin";
    }
};
var EditorIsSymbol = {
    reflectSymbol: function () {
        return "Editor";
    }
};
var ViewerIsSymbol = {
    reflectSymbol: function () {
        return "Viewer";
    }
};
var gqlSchemaGqlObject_Record1 = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlObject_Record(UserIsSymbol)()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(ageIsSymbol)(/* #__PURE__ */ gqlSchema(IntIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindScalarGqlN(IntIsSymbol)()(Prospero_Schema.scalarToResponseValueInt)))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(emailIsSymbol)(gqlSchema1)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ gqlSchemaFieldsCons(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "role";
    }
})(/* #__PURE__ */ gqlSchema(RoleIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindEnumGqlNon(RoleIsSymbol)(Test_Example_Types.genericRole_)(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(AdminIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(EditorIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(ViewerIsSymbol))))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(AdminIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(EditorIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(ViewerIsSymbol))))))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()())()()());
var gqlFieldArgsRecordFunctio = /* #__PURE__ */ Prospero_Schema.gqlFieldArgsRecordFunctio();
var userIsSymbol = {
    reflectSymbol: function () {
        return "user";
    }
};
var fromInputRecordCons = /* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()();
var gqlSchemaArgsCons1 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Metadata.hasGqlDefaultValue)(Prospero_Schema.gqlSchemaArgsNil);
var usersIsSymbol = {
    reflectSymbol: function () {
        return "users";
    }
};
var gqlSchemaArgsCons2 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(authorIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Metadata.hasGqlDefaultValue)(/* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(titleIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Metadata.hasGqlDefaultValue)(Prospero_Schema.gqlSchemaArgsNil));
var addUserIsSymbol = {
    reflectSymbol: function () {
        return "addUser";
    }
};
var gqlSchemaArgsCons3 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(emailIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Metadata.hasGqlDefaultValue)(gqlSchemaArgsCons1);
var graphql = /* #__PURE__ */ Prospero_RootResolver.graphql()()()(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "greeting";
    }
})(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(helloIsSymbol)(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "posts";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchemaGqlObject_Record)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(searchIsSymbol)(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(termIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(/* #__PURE__ */ Prospero_Schema.gqlSchemaGqlUnion_Variant({
    reflectSymbol: function () {
        return "SearchResult";
    }
})()(/* #__PURE__ */ Prospero_Schema.gqlVariantMembersCons(PostIsSymbol)(gqlSchemaGqlObject_Record)()(/* #__PURE__ */ Prospero_Schema.gqlVariantMembersCons(UserIsSymbol)(gqlSchemaGqlObject_Record1)()(Prospero_Schema.gqlVariantMembersNilRow))))))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(userIsSymbol)(/* #__PURE__ */ gqlSchemaRecordFunction(fromInputRecordCons)(gqlSchemaArgsCons1)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaybeGqlNullable(gqlSchemaGqlObject_Record1)()))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons1))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(usersIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchemaGqlObject_Record1)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()())()()())()()())()()()))(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "addPost";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(authorIsSymbol)(Prospero_InputValue.fromInputValueString)(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(titleIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())()())(gqlSchemaArgsCons2)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(gqlSchemaGqlObject_Record))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons2))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(addUserIsSymbol)(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(emailIsSymbol)(Prospero_InputValue.fromInputValueString)(fromInputRecordCons)()())(gqlSchemaArgsCons3)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(gqlSchemaGqlObject_Record1))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons3))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()))(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "newPost";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaEventSource(gqlSchemaGqlObject_Record))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()));
var liftEffect1 = /* #__PURE__ */ Effect_Class.liftEffect(Yoga_Om.monadEffectOm);
var fastify = /* #__PURE__ */ Yoga_Fastify_Fastify.fastify();
var keys1 = /* #__PURE__ */ Record_Studio_Keys.keys1();
var loggerIsSymbol = {
    reflectSymbol: function () {
        return "logger";
    }
};
var keysRLCons = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(loggerIsSymbol);
var newPostSourceIsSymbol = {
    reflectSymbol: function () {
        return "newPostSource";
    }
};
var keysRLCons1 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(newPostSourceIsSymbol);
var postRepoIsSymbol = {
    reflectSymbol: function () {
        return "postRepo";
    }
};
var keysRLCons2 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(postRepoIsSymbol);
var userRepoIsSymbol = {
    reflectSymbol: function () {
        return "userRepo";
    }
};
var keysRLCons3 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(userRepoIsSymbol);
var keysRLCons4 = /* #__PURE__ */ keysRLCons3(Record_Studio_Keys.keysRLNil);
var serveGraphQL = /* #__PURE__ */ Prospero_Fastify.serveGraphQL()()()()(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(/* #__PURE__ */ keysRLCons2(keysRLCons4)))));
var listen = /* #__PURE__ */ Yoga_Fastify_Fastify.listen();
var read = /* #__PURE__ */ Ref_Lifted.read(Effect_Class.monadEffectEffect);
var bind1 = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var pure1 = /* #__PURE__ */ Control_Applicative.pure(Effect_Aff.applicativeAff);
var eq = /* #__PURE__ */ Data_Eq.eq(Test_Example_Types.eqUserName);
var modify = /* #__PURE__ */ Ref_Lifted.modify(Effect_Class.monadEffectEffect);
var show = /* #__PURE__ */ Data_Show.show(/* #__PURE__ */ Data_Array_NonEmpty_Internal.showNonEmptyArray(Data_Show.showString));
var map2 = /* #__PURE__ */ Data_Functor.map(Data_Array_NonEmpty_Internal.functorNonEmptyArray);
var hmapRecord = /* #__PURE__ */ Heterogeneous_Mapping.hmapRecord();
var mapRecordWithIndexCons = /* #__PURE__ */ Heterogeneous_Mapping.mapRecordWithIndexCons(helloIsSymbol);
var constMapping = /* #__PURE__ */ Heterogeneous_Mapping.constMapping(/* #__PURE__ */ Yoga_Om.mappingCloseOmRowsOmRecor()());
var mapRecordWithIndexCons1 = /* #__PURE__ */ Heterogeneous_Mapping.mapRecordWithIndexCons(usersIsSymbol);
var keysRLCons5 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons({
    reflectSymbol: function () {
        return "url";
    }
});
var keysRLCons6 = /* #__PURE__ */ keysRLCons5(Record_Studio_Keys.keysRLNil);
var constMapping1 = /* #__PURE__ */ Heterogeneous_Mapping.constMapping(/* #__PURE__ */ Yoga_Om.mappingExpandAndRunOmReco()()()(/* #__PURE__ */ keys1(keysRLCons6))());
var map3 = /* #__PURE__ */ Data_Functor.map(Yoga_Om.functorOm);
var writeForeignRecord = /* #__PURE__ */ Yoga_JSON.writeForeignRecord();
var writeForeignRecord1 = /* #__PURE__ */ writeForeignRecord(Yoga_JSON.writeForeignFieldsNilRowR);
var query = /* #__PURE__ */ Prospero_Om.query()()()()()(writeForeignRecord1);
var readForeignRecord = /* #__PURE__ */ Yoga_JSON.readForeignRecord();
var readForeignFieldsCons = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "data";
    }
});
var readForeignFieldsCons1 = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "errors";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "message";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()()))))(Yoga_JSON.readForeignFieldsNilRowRo)()();
var readForeignFieldsCons2 = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(usersIsSymbol);
var readForeignFieldsCons3 = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(nameIsSymbol);
var readForeignFieldsCons4 = /* #__PURE__ */ readForeignFieldsCons3(Test_Example_Types.readForeignUserName)(Yoga_JSON.readForeignFieldsNilRowRo)()();
var topoWire1 = /* #__PURE__ */ Yoga_Om_Layer.topoWire1()()()()();
var keysRLCons7 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons({
    reflectSymbol: function () {
        return "scope";
    }
});
var keysRLCons8 = /* #__PURE__ */ keysRLCons7(Record_Studio_Keys.keysRLNil);
var keys11 = /* #__PURE__ */ keys1(keysRLCons8);
var postTableIsSymbol = {
    reflectSymbol: function () {
        return "postTable";
    }
};
var keysRLCons9 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(postTableIsSymbol);
var keysRLCons10 = /* #__PURE__ */ keysRLCons9(Record_Studio_Keys.keysRLNil);
var userTableIsSymbol = {
    reflectSymbol: function () {
        return "userTable";
    }
};
var keysRLCons11 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(userTableIsSymbol)(Record_Studio_Keys.keysRLNil);
var serverIsSymbol = {
    reflectSymbol: function () {
        return "server";
    }
};
var keysRLCons12 = /* #__PURE__ */ keysRLCons3(keysRLCons11);
var wireLayers = /* #__PURE__ */ Yoga_Om_Layer.wireLayers()(/* #__PURE__ */ topoWire1(loggerIsSymbol)()()()()(keys11)(keys11)(/* #__PURE__ */ keys1(Record_Studio_Keys.keysRLNil))()()()()()()(/* #__PURE__ */ topoWire1(newPostSourceIsSymbol)()()()()(keys11)(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(Record_Studio_Keys.keysRLNil)))()()()()()()(/* #__PURE__ */ topoWire1(postTableIsSymbol)()()()()(keys11)(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(Record_Studio_Keys.keysRLNil))))()()()()()()(/* #__PURE__ */ topoWire1(postRepoIsSymbol)()()()()(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons9(keysRLCons8)))(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(keysRLCons10))))()()()()()()(/* #__PURE__ */ topoWire1(userTableIsSymbol)()()()()(keys11)(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(/* #__PURE__ */ keysRLCons2(keysRLCons10)))))()()()()()()(/* #__PURE__ */ topoWire1(userRepoIsSymbol)()()()()(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons7(keysRLCons11)))(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(/* #__PURE__ */ keysRLCons2(/* #__PURE__ */ keysRLCons9(keysRLCons11))))))()()()()()()(/* #__PURE__ */ topoWire1(serverIsSymbol)()()()()(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(/* #__PURE__ */ keysRLCons2(/* #__PURE__ */ keysRLCons7(keysRLCons4))))))(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(/* #__PURE__ */ keysRLCons2(/* #__PURE__ */ keysRLCons9(keysRLCons12))))))()()()()()()(/* #__PURE__ */ topoWire1({
    reflectSymbol: function () {
        return "service";
    }
})()()()()(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons7(keysRLCons6)))(keys11)(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(/* #__PURE__ */ keysRLCons1(/* #__PURE__ */ keysRLCons2(/* #__PURE__ */ keysRLCons9(/* #__PURE__ */ Record_Studio_Keys.keysRLCons(serverIsSymbol)(/* #__PURE__ */ keysRLCons5(keysRLCons12))))))))()()()()()()(Yoga_Om_Layer.topoWireNil)))))))));
var discard3 = /* #__PURE__ */ discard(/* #__PURE__ */ Test_Spec.bindSpecT(Data_Identity.bindIdentity));
var it = /* #__PURE__ */ Test_Spec.it(Data_Identity.monadIdentity)(Test_Spec.exampleMUnit);
var scoped = /* #__PURE__ */ Yoga_Om_Layer.scoped()()();
var shouldEqual = /* #__PURE__ */ Test_Spec_Assertions.shouldEqual(Effect_Aff.monadThrowAff);
var shouldEqual1 = /* #__PURE__ */ shouldEqual(Data_Show.showString)(Data_Eq.eqString);
var shouldEqual2 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(Test_Example_Types.showUserName))(/* #__PURE__ */ Data_Eq.eqArray(Test_Example_Types.eqUserName));
var readForeignRecord1 = /* #__PURE__ */ readForeignRecord(readForeignFieldsCons4);
var runMutation = /* #__PURE__ */ Prospero_Client.runMutation()()()()()(/* #__PURE__ */ writeForeignRecord(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons(emailIsSymbol)(Yoga_JSON.writeForeignString)(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons(nameIsSymbol)(Yoga_JSON.writeForeignString)(Yoga_JSON.writeForeignFieldsNilRowR)()()())()()()))(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(addUserIsSymbol)(readForeignRecord1)(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))({
    reflectSymbol: function () {
        return "addUser(name: $name, email: $email) { name }";
    }
});
var shouldEqual3 = /* #__PURE__ */ shouldEqual(Test_Example_Types.showUserName)(Test_Example_Types.eqUserName);
var fail = /* #__PURE__ */ Test_Spec_Assertions.fail(Effect_Aff.monadThrowAff);
var runQuery = /* #__PURE__ */ Prospero_Client.runQuery()()()()();
var runQuery1 = /* #__PURE__ */ runQuery(writeForeignRecord1);
var runQuery2 = /* #__PURE__ */ runQuery1(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons2(/* #__PURE__ */ Yoga_JSON.readForeignArray(readForeignRecord1))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))({
    reflectSymbol: function () {
        return "users { name }";
    }
});
var readForeignFieldsCons5 = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(searchIsSymbol);
var readForeignGqlUnion = /* #__PURE__ */ Prospero_Client_GqlUnion.readForeignGqlUnion();
var postIsSymbol = {
    reflectSymbol: function () {
        return "post";
    }
};
var readGqlUnionCons = /* #__PURE__ */ Prospero_Client_GqlUnion.readGqlUnionCons(postIsSymbol);
var readForeignFieldsCons6 = /* #__PURE__ */ readForeignFieldsCons3(Test_Example_Types.readForeignAuthorName);
var readGqlUnionCons1 = /* #__PURE__ */ Prospero_Client_GqlUnion.readGqlUnionCons(userIsSymbol)(readForeignRecord1)()(Prospero_Client_GqlUnion.readGqlUnionNil);
var runQuery3 = /* #__PURE__ */ runQuery(/* #__PURE__ */ writeForeignRecord(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons(termIsSymbol)(Yoga_JSON.writeForeignString)(Yoga_JSON.writeForeignFieldsNilRowR)()()()))(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons5(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignGqlUnion(/* #__PURE__ */ readGqlUnionCons(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons6(Yoga_JSON.readForeignFieldsNilRowRo)()()))()(readGqlUnionCons1))))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))({
    reflectSymbol: function () {
        return "search(term: $term) { ... on User { name } ... on Post { name } }";
    }
});
var match = /* #__PURE__ */ Prospero_VariantHelper.match()()()();
var shouldEqual4 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(Data_Show.showString))(/* #__PURE__ */ Data_Eq.eqArray(Data_Eq.eqString));
var runQuery4 = /* #__PURE__ */ runQuery1(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons5(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignGqlUnion(/* #__PURE__ */ readGqlUnionCons(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons6(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(titleIsSymbol)(Test_Example_Types.readForeignPostTitle)(Yoga_JSON.readForeignFieldsNilRowRo)()())()()))()(readGqlUnionCons1))))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))({
    reflectSymbol: function () {
        return "search(term: \"alice\") {\x0a          ... on User { name }\x0a          ... on Post { title, name }\x0a        }";
    }
});
var variantTagsCons = /* #__PURE__ */ Data_Variant_Internal.variantTagsCons(/* #__PURE__ */ Data_Variant_Internal.variantTagsCons(Data_Variant_Internal.variantTagsNil)(userIsSymbol))(postIsSymbol);
var showRecord = /* #__PURE__ */ Data_Show.showRecord()();
var eqRec = /* #__PURE__ */ Data_Eq.eqRec();
var eqRowCons = /* #__PURE__ */ Data_Eq.eqRowCons(Data_Eq.eqRowNil)();
var shouldEqual5 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(/* #__PURE__ */ Prospero_Client_GqlUnion.showGqlUnion(/* #__PURE__ */ Data_Variant.showVariant()(variantTagsCons)(/* #__PURE__ */ Data_Variant.showVariantCons(/* #__PURE__ */ Data_Variant.showVariantCons(Data_Variant.showVariantNil)(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(nameIsSymbol)(Test_Example_Types.showUserName))))(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(nameIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(titleIsSymbol)(Test_Example_Types.showPostTitle))(Test_Example_Types.showAuthorName)))))))(/* #__PURE__ */ Data_Eq.eqArray(/* #__PURE__ */ Prospero_Client_GqlUnion.eqGqlUnion(/* #__PURE__ */ Data_Variant.eqVariant()(variantTagsCons)(/* #__PURE__ */ Data_Variant.eqVariantCons(/* #__PURE__ */ Data_Variant.eqVariantCons(Data_Variant.eqVariantNil)(/* #__PURE__ */ eqRec(/* #__PURE__ */ eqRowCons(nameIsSymbol)(Test_Example_Types.eqUserName))))(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(titleIsSymbol)(Test_Example_Types.eqPostTitle))()(nameIsSymbol)(Test_Example_Types.eqAuthorName)))))));
var tag = /* #__PURE__ */ Prospero_VariantHelper.tag()();
var tag1 = /* #__PURE__ */ tag(userIsSymbol);
var tag2 = /* #__PURE__ */ tag(postIsSymbol);

// Tables
var userTableLayer = function (initial) {
    return Yoga_Om_Layer.makeLayer(mapFlipped($$new(initial))(function (v) {
        return {
            userTable: v
        };
    }));
};
var serverHandleErrors = function (logger) {
    return {
        exception: function (err) {
            return discard1(error(logger)(Effect_Exception.message(err)))(function () {
                return liftEffect(Effect_Exception.throwException(err));
            });
        },
        wrongArgumentType: function (err) {
            return discard1(error(logger)(err))(function () {
                return liftEffect(Effect_Exception.throwException(Effect_Exception.error(err)));
            });
        }
    };
};
var schema = function (newPostSource) {
    var users = bind(bind(asks(function (v) {
        return v.userRepo;
    }))(function ($1018) {
        return toOm((function (v) {
            return v.findAll;
        })($1018));
    }))(function (all) {
        return pure(map(Prospero_Metadata.GqlObject_)(all));
    });
    var user = function (v) {
        return bind(ask)(function (v1) {
            return bind(toOm(v1.userRepo.findByName(v.name)))(function (result) {
                return pure(map1(Prospero_Metadata.GqlObject_)(result));
            });
        });
    };
    var search = function (v) {
        return discard2(logInfo("Searching")({
            term: v.term
        }))(function () {
            return bind(ask)(function (v1) {
                return bind(toOm(v1.userRepo.findAll))(function (allUsers) {
                    return bind(toOm(v1.postRepo.findAll))(function (allPosts) {
                        var t = Data_String_Common.toLower(v.term);
                        var matchingUsers = mapFlipped1(Data_Array.filter(function (u) {
                            return Data_String_CodeUnits.contains(t)(Data_String_Common.toLower(un(Test_Example_Types.UserName)(u.name)));
                        })(allUsers))(function (u) {
                            return inj1(Type_Proxy["Proxy"].value)(u);
                        });
                        var matchingPosts = mapFlipped1(Data_Array.filter(function (p) {
                            return Data_String_CodeUnits.contains(t)(Data_String_Common.toLower(un(Test_Example_Types.PostTitle)(p.title)));
                        })(allPosts))(function (p) {
                            return inj2(Type_Proxy["Proxy"].value)(p);
                        });
                        return pure(append(matchingUsers)(matchingPosts));
                    });
                });
            });
        });
    };
    var posts = bind(bind(asks(function (v) {
        return v.postRepo;
    }))(function ($1019) {
        return toOm((function (v) {
            return v.findAll;
        })($1019));
    }))(function (all) {
        return pure(map(Prospero_Metadata.GqlObject_)(all));
    });
    var hello = pure("world");
    var greeting = pure("Welcome!");
    var addUser = function (v) {
        return discard2(logInfo("Adding user")({
            name: v.name,
            email: v.email
        }))(function () {
            return bind(ask)(function (v1) {
                var user1 = {
                    name: v.name,
                    age: 0,
                    email: v.email,
                    role: Test_Example_Types.Viewer.value
                };
                return discard2(toOm(v1.userRepo.addUser(user1)))(function () {
                    return pure(user1);
                });
            });
        });
    };
    var addPost = function (v) {
        return discard2(logInfo("Adding post")({
            title: v.title,
            author: v.author
        }))(function () {
            return bind(ask)(function (v1) {
                var post = Test_Example_Types.mkPost(v.title)(v.author);
                return discard2(toOm(v1.postRepo.addPost(post)))(function () {
                    return discard2(emit(newPostSource)(post))(function () {
                        return pure(post);
                    });
                });
            });
        });
    };
    return graphql({
        hello: hello,
        greeting: greeting,
        users: users,
        user: user,
        posts: posts,
        search: search,
        addUser: addUser,
        addPost: addPost,
        newPost: newPostSource
    });
};
var serverLayer = function (logger) {
    var release = function (v) {
        return Yoga_Fastify_Fastify.close(v.server);
    };
    var acquire = bind(ask)(function (v) {
        return bind(liftEffect1(fastify({})))(function (server) {
            return discard2(serveGraphQL(schema(v.newPostSource))(serverHandleErrors(logger))(server))(function () {
                return bind(toOm(listen({
                    port: 0
                })(server)))(function (address) {
                    return pure({
                        server: server,
                        url: address + "/graphql"
                    });
                });
            });
        });
    });
    return Yoga_Om_Layer.makeScopedLayer(acquire)(release);
};
var postTableLayer = function (initial) {
    return Yoga_Om_Layer.makeLayer(mapFlipped($$new(initial))(function (v) {
        return {
            postTable: v
        };
    }));
};
var newPostSourceLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ mapFlipped(/* #__PURE__ */ liftEffect1(/* #__PURE__ */ Prospero_Subscription.mkEventSource(Effect_Class.monadEffectEffect)))(function (v) {
    return {
        newPostSource: v
    };
}));
var makeUserRepo = function (ref) {
    return {
        findAll: liftEffect(read(ref)),
        findByName: function (name) {
            return bind1(liftEffect(read(ref)))(function (users) {
                return pure1(Data_Array.head(Data_Array.filter(function (u) {
                    return eq(u.name)(name);
                })(users)));
            });
        },
        addUser: function (user) {
            return liftEffect(modify(Data_Function.flip(Data_Array.snoc)(user))(ref));
        }
    };
};
var userRepoLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ bind(ask)(function (v) {
    return pure({
        userRepo: makeUserRepo(v.userTable)
    });
}));
var makePostRepo = function (ref) {
    return {
        findAll: liftEffect(read(ref)),
        addPost: function (post) {
            return liftEffect(modify(Data_Function.flip(Data_Array.snoc)(post))(ref));
        }
    };
};
var postRepoLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ bind(ask)(function (v) {
    return pure({
        postRepo: makePostRepo(v.postTable)
    });
}));

// Logger layer
var loggerLayer = function (logger) {
    return Yoga_Om_Layer.makeLayer(pure({
        logger: logger
    }));
};

// Errors
var handleErrors = {
    exception: function (err) {
        return liftEffect(Effect_Exception.throwException(err));
    },
    wrongArgumentType: function (err) {
        return liftEffect(Effect_Exception.throwException(Effect_Exception.error(err)));
    },
    queryError: function (errs) {
        return liftEffect(Effect_Exception.throwException(Effect_Exception.error(show(map2(function (v) {
            return v.message;
        })(errs)))));
    }
};
var serviceLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ bind(/* #__PURE__ */ Yoga_Om.runOmsInOm()()()(/* #__PURE__ */ hmapRecord(/* #__PURE__ */ mapRecordWithIndexCons(constMapping)(/* #__PURE__ */ mapRecordWithIndexCons1(constMapping)(Heterogeneous_Mapping.mapRecordWithIndexNil)()())()()))(/* #__PURE__ */ hmapRecord(/* #__PURE__ */ mapRecordWithIndexCons(constMapping1)(/* #__PURE__ */ mapRecordWithIndexCons1(constMapping1)(Heterogeneous_Mapping.mapRecordWithIndexNil)()())()()))(handleErrors)({
    hello: /* #__PURE__ */ map3(function (v) {
        return v.hello;
    })(/* #__PURE__ */ Prospero_Om.recoverPartialSuccess(/* #__PURE__ */ query(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(helloIsSymbol)(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))(helloIsSymbol))),
    users: /* #__PURE__ */ map3(function (v) {
        return v.users;
    })(/* #__PURE__ */ Prospero_Om.recoverPartialSuccess(/* #__PURE__ */ query(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons2(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(ageIsSymbol)(Test_Example_Types.readForeignAge)(readForeignFieldsCons4)()())))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))({
        reflectSymbol: function () {
            return "users { name age }";
        }
    })))
}))(function (service) {
    return pure({
        service: service
    });
}));

// Spec
var exampleSpec = /* #__PURE__ */ (function () {
    var appLayer = function (logger) {
        return wireLayers({
            service: serviceLayer,
            server: serverLayer(logger),
            userRepo: userRepoLayer,
            postRepo: postRepoLayer,
            userTable: userTableLayer([ {
                name: "Alice",
                age: 30,
                email: "alice@example.com",
                role: Test_Example_Types.Admin.value
            }, {
                name: "Bob",
                age: 25,
                email: "bob@example.com",
                role: Test_Example_Types.Editor.value
            } ]),
            postTable: postTableLayer([ Test_Example_Types.mkPost("Hello World")("Alice"), Test_Example_Types.mkPost("GraphQL is great")("Bob"), Test_Example_Types.mkPost("Alice in Wonderland")("Bob") ]),
            newPostSource: newPostSourceLayer,
            logger: loggerLayer(logger)
        });
    };
    return Test_Spec.describe(Data_Identity.monadIdentity)("Example app")(discard3(it("queries hello and users via typed client through layers")(bind1(liftEffect(Yoga_Pino.pino))(function (logger) {
        return scoped(serverHandleErrors(logger))(appLayer(logger))(function (v) {
            return bind1(v.service.hello)(function (hello) {
                return discard1(shouldEqual1(hello)("world"))(function () {
                    return bind1(v.service.users)(function (users) {
                        return shouldEqual2(mapFlipped1(users)(function (v1) {
                            return v1.name;
                        }))([ "Alice", "Bob" ]);
                    });
                });
            });
        });
    })))(function () {
        return discard3(it("mutations add data visible to subsequent queries")(bind1(liftEffect(Yoga_Pino.pino))(function (logger) {
            return scoped(serverHandleErrors(logger))(appLayer(logger))(function (v) {
                return bind1(runMutation(v.url)({
                    name: "Charlie",
                    email: "c@x.com"
                }))(function (r1) {
                    return discard1((function () {
                        var v1 = Prospero_Client.recoverPartialSuccess(r1);
                        if (v1 instanceof Data_Maybe.Just) {
                            return shouldEqual3(v1.value0.result.addUser.name)("Charlie");
                        };
                        if (v1 instanceof Data_Maybe.Nothing) {
                            return fail("expected Success");
                        };
                        throw new Error("Failed pattern match at Test.Example (line 57, column 7 - line 59, column 43): " + [ v1.constructor.name ]);
                    })())(function () {
                        return bind1(runQuery2(v.url)({}))(function (r2) {
                            var v1 = Prospero_Client.recoverPartialSuccess(r2);
                            if (v1 instanceof Data_Maybe.Just) {
                                return shouldEqual2(map(function (v2) {
                                    return v2.name;
                                })(v1.value0.result.users))([ "Alice", "Bob", "Charlie" ]);
                            };
                            if (v1 instanceof Data_Maybe.Nothing) {
                                return fail("expected Success");
                            };
                            throw new Error("Failed pattern match at Test.Example (line 61, column 7 - line 63, column 43): " + [ v1.constructor.name ]);
                        });
                    });
                });
            });
        })))(function () {
            return discard3(it("search with same-shape fragments produces GqlUnion")(bind1(liftEffect(Yoga_Pino.pino))(function (logger) {
                return scoped(serverHandleErrors(logger))(appLayer(logger))(function (v) {
                    return bind1(runQuery3(v.url)({
                        term: "alice"
                    }))(function (r) {
                        var v1 = Prospero_Client.recoverPartialSuccess(r);
                        if (v1 instanceof Data_Maybe.Just) {
                            var result = mapFlipped1(v1.value0.result.search)(match({
                                user: (function () {
                                    var $1020 = un(Test_Example_Types.UserName);
                                    return function ($1021) {
                                        return $1020((function (v2) {
                                            return v2.name;
                                        })($1021));
                                    };
                                })(),
                                post: (function () {
                                    var $1022 = un(Test_Example_Types.AuthorName);
                                    return function ($1023) {
                                        return $1022((function (v2) {
                                            return v2.name;
                                        })($1023));
                                    };
                                })()
                            }));
                            return shouldEqual4(result)([ "Alice", "Bob" ]);
                        };
                        if (v1 instanceof Data_Maybe.Nothing) {
                            return fail("expected Success");
                        };
                        throw new Error("Failed pattern match at Test.Example (line 69, column 7 - line 73, column 43): " + [ v1.constructor.name ]);
                    });
                });
            })))(function () {
                return it("search with different-shape fragments uses GqlUnion")(bind1(liftEffect(Yoga_Pino.pino))(function (logger) {
                    return scoped(serverHandleErrors(logger))(appLayer(logger))(function (v) {
                        return bind1(runQuery4(v.url)({}))(function (r) {
                            if (r instanceof Prospero_Client.Success) {
                                return shouldEqual5(r.value0.search)([ tag1({
                                    name: "Alice"
                                }), tag2({
                                    name: "Bob",
                                    title: "Alice in Wonderland"
                                }) ]);
                            };
                            return fail("expected Success");
                        });
                    });
                }));
            });
        });
    }));
})();
export {
    exampleSpec
};
