import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Reader_Class from "../Control.Monad.Reader.Class/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Newtype from "../Data.Newtype/index.js";
import * as Dev_Schema from "../Dev.Schema/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Class_Console from "../Effect.Class.Console/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Effect_Ref from "../Effect.Ref/index.js";
import * as Prospero_Fastify from "../Prospero.Fastify/index.js";
import * as Prospero_InputValue from "../Prospero.InputValue/index.js";
import * as Prospero_Metadata from "../Prospero.Metadata/index.js";
import * as Prospero_RootResolver from "../Prospero.RootResolver/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Yoga_Fastify_Fastify from "../Yoga.Fastify.Fastify/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
var nameIsSymbol = {
    reflectSymbol: function () {
        return "name";
    }
};
var gqlSchemaArgsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil);
var CharacterIsSymbol = {
    reflectSymbol: function () {
        return "Character";
    }
};
var gqlSchema = /* #__PURE__ */ Prospero_Schema.gqlSchema()(CharacterIsSymbol)(/* #__PURE__ */ Prospero_Schema.gqlSchemaByKindObjectGqlN(CharacterIsSymbol)()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "age";
    }
})(Prospero_Schema.gqlSchemaIntGqlNonNullGql)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(nameIsSymbol)(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()()));
var bind = /* #__PURE__ */ Control_Bind.bind(Yoga_Om.bindOm);
var ask = /* #__PURE__ */ Control_Monad_Reader_Class.ask(Yoga_Om.monadAskOm);
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var bind1 = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var pure = /* #__PURE__ */ Control_Applicative.pure(Effect_Aff.applicativeAff);
var un = /* #__PURE__ */ Data_Newtype.un();
var fastify = /* #__PURE__ */ Yoga_Fastify_Fastify.fastify();
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit)(Effect_Aff.bindAff);
var runOm = /* #__PURE__ */ Yoga_Om.runOm()()();
var listen = /* #__PURE__ */ Yoga_Fastify_Fastify.listen();
var log = /* #__PURE__ */ Effect_Class_Console.log(Effect_Aff.monadEffectAff);

// Schema
var schema = /* #__PURE__ */ Prospero_RootResolver.graphql()()()(/* #__PURE__ */ Prospero_Schema.gqlSchemaRecordGqlNonNull()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "character";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaRecordFunction()(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaybeGqlNullable(gqlSchema)()))()())()(/* #__PURE__ */ Prospero_Schema.gqlFieldArgsRecordFunctio()(gqlSchemaArgsCons))(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "characters";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchema)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "hello";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaStringGqlNonNull))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Metadata.hasGqlDescription)(Prospero_Metadata.hasGqlDeprecated)(Prospero_Metadata.hasGqlCost)(Prospero_Metadata.hasGqlCacheControl)(Prospero_Metadata.hasGqlName)(Prospero_Metadata.hasGqlExcluded)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()()))({
    hello: /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm)("world"),
    characters: /* #__PURE__ */ bind(ask)(function (v) {
        return Yoga_Om.fromAff(v.characterRepo.findAll);
    }),
    character: function (v) {
        return bind(ask)(function (v1) {
            return Yoga_Om.fromAff(v1.characterRepo.findByName(v.name));
        });
    }
});
var makeCharacterRepo = function (ref) {
    return {
        findAll: liftEffect(Effect_Ref.read(ref)),
        findByName: function (name) {
            return bind1(liftEffect(Effect_Ref.read(ref)))(function (chars) {
                return pure(Data_Array.head(Data_Array.filter(function (c) {
                    return (un(Dev_Schema.Character)(c)).name === name;
                })(chars)));
            });
        }
    };
};

// Errors
var handleErrors = {
    exception: function (err) {
        return liftEffect(Effect_Exception.throwException(err));
    },
    argumentCoercion: function (msg) {
        return liftEffect(Effect_Exception.throwException(Effect_Exception.error(msg)));
    }
};
var bob = {
    name: "Bob",
    age: 25
};

// Data
var alice = {
    name: "Alice",
    age: 30
};
var main = /* #__PURE__ */ Effect_Aff.launchAff_(/* #__PURE__ */ bind1(/* #__PURE__ */ liftEffect(/* #__PURE__ */ Effect_Ref["new"]([ alice, bob ])))(function (table) {
    var characterRepo = makeCharacterRepo(table);
    return bind1(liftEffect(fastify({})))(function (server) {
        return discard(liftEffect(Prospero_Fastify.serveGraphQL(schema)(server)(runOm({
            characterRepo: characterRepo
        })(handleErrors))))(function () {
            return bind1(listen({
                port: 4000,
                host: "0.0.0.0"
            })(server))(function () {
                return log("Server running on http://localhost:4000/graphql");
            });
        });
    });
}));
export {
    main,
    schema,
    handleErrors,
    makeCharacterRepo,
    alice,
    bob
};
