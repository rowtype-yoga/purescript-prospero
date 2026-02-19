import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Reader_Class from "../Control.Monad.Reader.Class/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Array_NonEmpty_Internal from "../Data.Array.NonEmpty.Internal/index.js";
import * as Data_Foldable from "../Data.Foldable/index.js";
import * as Data_Function from "../Data.Function/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_Newtype from "../Data.Newtype/index.js";
import * as Data_Semigroup from "../Data.Semigroup/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_String_CodeUnits from "../Data.String.CodeUnits/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Dev_Example_Types from "../Dev.Example.Types/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Class_Console from "../Effect.Class.Console/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Effect_Ref from "../Effect.Ref/index.js";
import * as Heterogeneous_Mapping from "../Heterogeneous.Mapping/index.js";
import * as Prospero_Client from "../Prospero.Client/index.js";
import * as Prospero_Fastify from "../Prospero.Fastify/index.js";
import * as Prospero_InputValue from "../Prospero.InputValue/index.js";
import * as Prospero_Metadata from "../Prospero.Metadata/index.js";
import * as Prospero_Om from "../Prospero.Om/index.js";
import * as Prospero_RootResolver from "../Prospero.RootResolver/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Prospero_Subscription from "../Prospero.Subscription/index.js";
import * as Record_Studio_Keys from "../Record.Studio.Keys/index.js";
import * as Yoga_Fastify_Fastify from "../Yoga.Fastify.Fastify/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
import * as Yoga_Om_Layer from "../Yoga.Om.Layer/index.js";
var mapFlipped = /* #__PURE__ */ Data_Functor.mapFlipped(Yoga_Om.functorOm);
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Yoga_Om.monadEffectOm);
var liftEffect1 = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var gqlSchemaRecordGqlNonNull = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordGqlNonNull();
var helloIsSymbol = {
    reflectSymbol: function () {
        return "hello";
    }
};
var gqlSchema = /* #__PURE__ */ Prospero_Schema.gqlSchema();
var PostIsSymbol = {
    reflectSymbol: function () {
        return "Post";
    }
};
var authorIsSymbol = {
    reflectSymbol: function () {
        return "author";
    }
};
var titleIsSymbol = {
    reflectSymbol: function () {
        return "title";
    }
};
var gqlSchema1 = /* #__PURE__ */ gqlSchema(PostIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(PostIsSymbol)()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(authorIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaDeprecated(Prospero_Schema.gqlSchemaStringGqlNonNull))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(/* #__PURE__ */ Prospero_Metadata.hasGqlDeprecatedDeprecate({
    reflectSymbol: function () {
        return "Use the author query instead";
    }
}))(/* #__PURE__ */ Prospero_Metadata.hasGqlCostDeprecated(Prospero_Metadata.hasGqlCost))(/* #__PURE__ */ Prospero_Metadata.hasGqlCacheControlDepreca(Prospero_Metadata.hasGqlCacheControl))(/* #__PURE__ */ Prospero_Metadata.hasGqlNameDeprecated(Prospero_Metadata.hasGqlName))(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(titleIsSymbol)(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()));
var gqlSchemaRecordFunction = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordFunction();
var termIsSymbol = {
    reflectSymbol: function () {
        return "term";
    }
};
var gqlSchemaArgsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(termIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil);
var SearchResultIsSymbol = {
    reflectSymbol: function () {
        return "SearchResult";
    }
};
var UserIsSymbol = {
    reflectSymbol: function () {
        return "User";
    }
};
var ageIsSymbol = {
    reflectSymbol: function () {
        return "age";
    }
};
var emailIsSymbol = {
    reflectSymbol: function () {
        return "email";
    }
};
var EmailIsSymbol = {
    reflectSymbol: function () {
        return "Email";
    }
};
var nameIsSymbol = {
    reflectSymbol: function () {
        return "name";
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
var gqlSchema2 = /* #__PURE__ */ gqlSchema(UserIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(UserIsSymbol)()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(ageIsSymbol)(Prospero_Schema.gqlSchemaIntGqlNonNullGql)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(emailIsSymbol)(/* #__PURE__ */ gqlSchema(EmailIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindScalarGqlN(EmailIsSymbol)()))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(nameIsSymbol)(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "role";
    }
})(/* #__PURE__ */ gqlSchema(RoleIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindEnumGqlNon(RoleIsSymbol)(Dev_Example_Types.genericRole_)(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(AdminIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(EditorIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(ViewerIsSymbol))))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(AdminIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(EditorIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(ViewerIsSymbol))))))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()())()()()));
var gqlFieldArgsRecordFunctio = /* #__PURE__ */ Prospero_Schema.gqlFieldArgsRecordFunctio();
var fromInputRecordCons = /* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()();
var gqlSchemaArgsCons1 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil);
var usersIsSymbol = {
    reflectSymbol: function () {
        return "users";
    }
};
var gqlSchemaArgsCons2 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(authorIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(/* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(titleIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil));
var gqlSchemaArgsCons3 = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(emailIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(gqlSchemaArgsCons1);
var graphql = /* #__PURE__ */ Prospero_RootResolver.graphql()()()(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(helloIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaStringGqlNonNull))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "posts";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchema1)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "search";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(termIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(/* #__PURE__ */ gqlSchema(SearchResultIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindUnionGqlNo(SearchResultIsSymbol)(Dev_Example_Types.genericSearchResult_)(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersSum(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersConstructo({
    reflectSymbol: function () {
        return "UserResult";
    }
})(gqlSchema2))(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersConstructo({
    reflectSymbol: function () {
        return "PostResult";
    }
})(gqlSchema1)))))))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "user";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(fromInputRecordCons)(gqlSchemaArgsCons1)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaybeGqlNullable(gqlSchema2)()))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons1))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(usersIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchema2)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()())()()())()()()))(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "addPost";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(authorIsSymbol)(Prospero_InputValue.fromInputValueString)(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(titleIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())()())(gqlSchemaArgsCons2)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(gqlSchema1))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons2))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "addUser";
    }
})(/* #__PURE__ */ gqlSchemaRecordFunction(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(emailIsSymbol)(Prospero_InputValue.fromInputValueString)(fromInputRecordCons)()())(gqlSchemaArgsCons3)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(gqlSchema2))()())()(/* #__PURE__ */ gqlFieldArgsRecordFunctio(gqlSchemaArgsCons3))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()))(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "newPost";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaEventSource(gqlSchema1))()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()));
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var bind = /* #__PURE__ */ Control_Bind.bind(Yoga_Om.bindOm);
var asks = /* #__PURE__ */ Control_Monad_Reader_Class.asks(Yoga_Om.monadAskOm);
var toOm = /* #__PURE__ */ Yoga_Om.toOm(Yoga_Om.toOmAff);
var ask = /* #__PURE__ */ Control_Monad_Reader_Class.ask(Yoga_Om.monadAskOm);
var mapFlipped1 = /* #__PURE__ */ Data_Functor.mapFlipped(Data_Functor.functorArray);
var un = /* #__PURE__ */ Data_Newtype.un();
var append = /* #__PURE__ */ Data_Semigroup.append(Data_Semigroup.semigroupArray);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit);
var discard1 = /* #__PURE__ */ discard(Yoga_Om.bindOm);
var fastify = /* #__PURE__ */ Yoga_Fastify_Fastify.fastify();
var serveGraphQL = /* #__PURE__ */ Prospero_Fastify.serveGraphQL()()();
var bind1 = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var pure1 = /* #__PURE__ */ Control_Applicative.pure(Effect_Aff.applicativeAff);
var show = /* #__PURE__ */ Data_Show.show(/* #__PURE__ */ Data_Array_NonEmpty_Internal.showNonEmptyArray(Data_Show.showString));
var map = /* #__PURE__ */ Data_Functor.map(Data_Array_NonEmpty_Internal.functorNonEmptyArray);
var hmapRecord = /* #__PURE__ */ Heterogeneous_Mapping.hmapRecord();
var mapRecordWithIndexCons = /* #__PURE__ */ Heterogeneous_Mapping.mapRecordWithIndexCons(helloIsSymbol);
var constMapping = /* #__PURE__ */ Heterogeneous_Mapping.constMapping(/* #__PURE__ */ Yoga_Om.mappingCloseOmRowsOmRecor()());
var mapRecordWithIndexCons1 = /* #__PURE__ */ Heterogeneous_Mapping.mapRecordWithIndexCons(usersIsSymbol);
var keys1 = /* #__PURE__ */ Record_Studio_Keys.keys1();
var clientIsSymbol = {
    reflectSymbol: function () {
        return "client";
    }
};
var keysRLCons = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(clientIsSymbol);
var constMapping1 = /* #__PURE__ */ Heterogeneous_Mapping.constMapping(/* #__PURE__ */ Yoga_Om.mappingExpandAndRunOmReco()()()(/* #__PURE__ */ keys1(/* #__PURE__ */ keysRLCons(Record_Studio_Keys.keysRLNil)))());
var onError = /* #__PURE__ */ Yoga_Om.onError({
    reflectSymbol: function () {
        return "partialSuccess";
    }
})();
var query = /* #__PURE__ */ Prospero_Om.query()()()();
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
var listen = /* #__PURE__ */ Yoga_Fastify_Fastify.listen();
var topoWire1 = /* #__PURE__ */ Yoga_Om_Layer.topoWire1()()()()();
var newPostSourceIsSymbol = {
    reflectSymbol: function () {
        return "newPostSource";
    }
};
var keysRLCons1 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons({
    reflectSymbol: function () {
        return "scope";
    }
});
var keysRLCons2 = /* #__PURE__ */ keysRLCons1(Record_Studio_Keys.keysRLNil);
var keys11 = /* #__PURE__ */ keys1(keysRLCons2);
var postTableIsSymbol = {
    reflectSymbol: function () {
        return "postTable";
    }
};
var keysRLCons3 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(newPostSourceIsSymbol);
var postRepoIsSymbol = {
    reflectSymbol: function () {
        return "postRepo";
    }
};
var keysRLCons4 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(postTableIsSymbol);
var keysRLCons5 = /* #__PURE__ */ keysRLCons4(Record_Studio_Keys.keysRLNil);
var userTableIsSymbol = {
    reflectSymbol: function () {
        return "userTable";
    }
};
var keysRLCons6 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(postRepoIsSymbol);
var userRepoIsSymbol = {
    reflectSymbol: function () {
        return "userRepo";
    }
};
var keysRLCons7 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(userTableIsSymbol)(Record_Studio_Keys.keysRLNil);
var serverIsSymbol = {
    reflectSymbol: function () {
        return "server";
    }
};
var keysRLCons8 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(userRepoIsSymbol);
var keysRLCons9 = /* #__PURE__ */ keysRLCons8(keysRLCons7);
var keysRLCons10 = /* #__PURE__ */ Record_Studio_Keys.keysRLCons(serverIsSymbol);
var keysRLCons11 = /* #__PURE__ */ keysRLCons3(/* #__PURE__ */ keysRLCons6(/* #__PURE__ */ keysRLCons4(/* #__PURE__ */ keysRLCons10(keysRLCons9))));
var discard2 = /* #__PURE__ */ discard(Effect_Aff.bindAff);
var log = /* #__PURE__ */ Effect_Class_Console.log(Effect_Aff.monadEffectAff);
var traverse_ = /* #__PURE__ */ Data_Foldable.traverse_(Effect_Aff.applicativeAff)(Data_Foldable.foldableArray);
var show1 = /* #__PURE__ */ Data_Show.show(Data_Show.showInt);

// Tables
var userTableLayer = function (initial) {
    return Yoga_Om_Layer.makeLayer(mapFlipped(liftEffect(Effect_Ref["new"](initial)))(function (ref) {
        return {
            userTable: ref
        };
    }));
};
var serverHandleErrors = {
    exception: function (err) {
        return liftEffect1(Effect_Exception.throwException(err));
    },
    wrongArgumentType: function (err) {
        return liftEffect1(Effect_Exception.throwException(Effect_Exception.error(err)));
    }
};
var schema = function (newPostSource) {
    return graphql({
        hello: pure("world"),
        users: bind(asks(function (v) {
            return v.userRepo;
        }))(function ($754) {
            return toOm((function (v) {
                return v.findAll;
            })($754));
        }),
        user: function (v) {
            return bind(asks(function (v1) {
                return v1.userRepo;
            }))(function (r) {
                return toOm(r.findByName(v.name));
            });
        },
        posts: bind(asks(function (v) {
            return v.postRepo;
        }))(function ($755) {
            return toOm((function (v) {
                return v.findAll;
            })($755));
        }),
        search: function (v) {
            return bind(ask)(function (v1) {
                return bind(toOm(v1.userRepo.findAll))(function (allUsers) {
                    return bind(toOm(v1.postRepo.findAll))(function (allPosts) {
                        var t = Data_String_Common.toLower(v.term);
                        var matchingUsers = mapFlipped1(Data_Array.filter(function (u) {
                            return Data_String_CodeUnits.contains(t)(Data_String_Common.toLower((un(Dev_Example_Types.User)(u)).name));
                        })(allUsers))(Dev_Example_Types.UserResult.create);
                        var matchingPosts = mapFlipped1(Data_Array.filter(function (p) {
                            return Data_String_CodeUnits.contains(t)(Data_String_Common.toLower((un(Dev_Example_Types.Post)(p)).title));
                        })(allPosts))(Dev_Example_Types.PostResult.create);
                        return pure(append(matchingUsers)(matchingPosts));
                    });
                });
            });
        },
        addUser: function (v) {
            return bind(ask)(function (v1) {
                var user = {
                    name: v.name,
                    age: 0,
                    email: v.email,
                    role: Dev_Example_Types.Viewer.value
                };
                return discard1(toOm(v1.userRepo.addUser(user)))(function () {
                    return pure(user);
                });
            });
        },
        addPost: function (v) {
            return bind(ask)(function (v1) {
                var post = Dev_Example_Types.mkPost(v.title)(v.author);
                return discard1(toOm(v1.postRepo.addPost(post)))(function () {
                    return discard1(liftEffect(Prospero_Subscription.emit(newPostSource)(post)))(function () {
                        return pure(post);
                    });
                });
            });
        },
        newPost: newPostSource
    });
};
var serverLayer = /* #__PURE__ */ (function () {
    var release = function (v) {
        return Yoga_Fastify_Fastify.close(v.server);
    };
    var acquire = bind(ask)(function (v) {
        return bind(liftEffect(fastify({})))(function (server) {
            var ctx = {
                userRepo: v.userRepo,
                postRepo: v.postRepo,
                newPostSource: v.newPostSource
            };
            return discard1(liftEffect(serveGraphQL(schema(v.newPostSource))(ctx)(serverHandleErrors)(server)))(function () {
                return pure({
                    server: server
                });
            });
        });
    });
    return Yoga_Om_Layer.makeScopedLayer(acquire)(release);
})();
var postTableLayer = function (initial) {
    return Yoga_Om_Layer.makeLayer(mapFlipped(liftEffect(Effect_Ref["new"](initial)))(function (ref) {
        return {
            postTable: ref
        };
    }));
};
var newPostSourceLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ mapFlipped(/* #__PURE__ */ liftEffect(Prospero_Subscription.mkEventSource))(function (source) {
    return {
        newPostSource: source
    };
}));
var makeUserRepo = function (ref) {
    return {
        findAll: liftEffect1(Effect_Ref.read(ref)),
        findByName: function (name) {
            return bind1(liftEffect1(Effect_Ref.read(ref)))(function (users) {
                return pure1(Data_Array.head(Data_Array.filter(function (u) {
                    return (un(Dev_Example_Types.User)(u)).name === name;
                })(users)));
            });
        },
        addUser: function (user) {
            return liftEffect1(Effect_Ref.modify_(Data_Function.flip(Data_Array.snoc)(user))(ref));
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
        findAll: liftEffect1(Effect_Ref.read(ref)),
        addPost: function (post) {
            return liftEffect1(Effect_Ref.modify_(Data_Function.flip(Data_Array.snoc)(post))(ref));
        }
    };
};
var postRepoLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ bind(ask)(function (v) {
    return pure({
        postRepo: makePostRepo(v.postTable)
    });
}));

// Errors
var handleErrors = {
    exception: function (err) {
        return liftEffect1(Effect_Exception.throwException(err));
    },
    wrongArgumentType: function (err) {
        return liftEffect1(Effect_Exception.throwException(Effect_Exception.error(err)));
    },
    queryError: function (errs) {
        return liftEffect1(Effect_Exception.throwException(Effect_Exception.error(show(map(function (v) {
            return v.message;
        })(errs)))));
    }
};
var serviceLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ bind(/* #__PURE__ */ Yoga_Om.runOmsInOm()()()(/* #__PURE__ */ hmapRecord(/* #__PURE__ */ mapRecordWithIndexCons(constMapping)(/* #__PURE__ */ mapRecordWithIndexCons1(constMapping)(Heterogeneous_Mapping.mapRecordWithIndexNil)()())()()))(/* #__PURE__ */ hmapRecord(/* #__PURE__ */ mapRecordWithIndexCons(constMapping1)(/* #__PURE__ */ mapRecordWithIndexCons1(constMapping1)(Heterogeneous_Mapping.mapRecordWithIndexNil)()())()()))(handleErrors)({
    hello: /* #__PURE__ */ Data_Functor.map(Yoga_Om.functorOm)(function (v) {
        return v.hello;
    })(/* #__PURE__ */ onError(function (v) {
        return pure(v.data);
    })(/* #__PURE__ */ query(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(helloIsSymbol)(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))(helloIsSymbol))),
    users: /* #__PURE__ */ mapFlipped(/* #__PURE__ */ onError(function (v) {
        return pure(v.data);
    })(/* #__PURE__ */ query(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(usersIsSymbol)(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(ageIsSymbol)(Yoga_JSON.readForeignInt)(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(nameIsSymbol)(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())()())))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(readForeignFieldsCons1)()()))({
        reflectSymbol: function () {
            return "users { name age }";
        }
    })))(function (v) {
        return v.users;
    })
}))(function (service) {
    return pure({
        service: service
    });
}));

// Client layer
var clientLayer = /* #__PURE__ */ Yoga_Om_Layer.makeLayer(/* #__PURE__ */ bind(ask)(function (v) {
    return bind(toOm(listen({
        port: 0
    })(v.server)))(function (address) {
        return pure({
            client: Prospero_Client.queryClient(address + "/graphql")
        });
    });
}));

// App
var main = /* #__PURE__ */ (function () {
    var appLayer = Yoga_Om_Layer.wireLayers()(topoWire1(newPostSourceIsSymbol)()()()()(keys11)(keys11)(keys1(Record_Studio_Keys.keysRLNil))()()()()()()(topoWire1(postTableIsSymbol)()()()()(keys11)(keys11)(keys1(keysRLCons3(Record_Studio_Keys.keysRLNil)))()()()()()()(topoWire1(postRepoIsSymbol)()()()()(keys1(keysRLCons4(keysRLCons2)))(keys11)(keys1(keysRLCons3(keysRLCons5)))()()()()()()(topoWire1(userTableIsSymbol)()()()()(keys11)(keys11)(keys1(keysRLCons3(keysRLCons6(keysRLCons5))))()()()()()()(topoWire1(userRepoIsSymbol)()()()()(keys1(keysRLCons1(keysRLCons7)))(keys11)(keys1(keysRLCons3(keysRLCons6(keysRLCons4(keysRLCons7)))))()()()()()()(topoWire1(serverIsSymbol)()()()()(keys1(keysRLCons3(keysRLCons6(keysRLCons1(keysRLCons8(Record_Studio_Keys.keysRLNil))))))(keys11)(keys1(keysRLCons3(keysRLCons6(keysRLCons4(keysRLCons9)))))()()()()()()(topoWire1(clientIsSymbol)()()()()(keys1(keysRLCons1(keysRLCons10(Record_Studio_Keys.keysRLNil))))(keys11)(keys1(keysRLCons11))()()()()()()(topoWire1({
        reflectSymbol: function () {
            return "service";
        }
    })()()()()(keys1(keysRLCons(keysRLCons2)))(keys11)(keys1(keysRLCons(keysRLCons11)))()()()()()()(Yoga_Om_Layer.topoWireNil)))))))))({
        service: serviceLayer,
        client: clientLayer,
        server: serverLayer,
        userRepo: userRepoLayer,
        postRepo: postRepoLayer,
        userTable: userTableLayer([ {
            name: "Alice",
            age: 30,
            email: "alice@example.com",
            role: Dev_Example_Types.Admin.value
        }, {
            name: "Bob",
            age: 25,
            email: "bob@example.com",
            role: Dev_Example_Types.Editor.value
        } ]),
        postTable: postTableLayer([ Dev_Example_Types.mkPost("Hello World")("Alice"), Dev_Example_Types.mkPost("GraphQL is great")("Bob") ]),
        newPostSource: newPostSourceLayer
    });
    return Effect_Aff.launchAff_(Yoga_Om_Layer.scoped()()()(serverHandleErrors)(appLayer)(function (v) {
        return bind1(v.service.hello)(function (hello) {
            return bind1(v.service.users)(function (users) {
                return discard2(log(hello))(function () {
                    return traverse_(function (u) {
                        return log(u.name + (", age " + show1(u.age)));
                    })(users);
                });
            });
        });
    }));
})();
export {
    main,
    serviceLayer,
    clientLayer,
    serverLayer,
    serverHandleErrors,
    schema,
    handleErrors,
    userRepoLayer,
    makeUserRepo,
    postRepoLayer,
    makePostRepo,
    userTableLayer,
    postTableLayer,
    newPostSourceLayer
};
