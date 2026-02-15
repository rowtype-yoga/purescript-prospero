import * as $foreign from "./foreign.js";
import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Data_Either from "../Data.Either/index.js";
import * as Data_Eq from "../Data.Eq/index.js";
import * as Data_Identity from "../Data.Identity/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Foreign from "../Foreign/index.js";
import * as Promise_Aff from "../Promise.Aff/index.js";
import * as Prospero_GraphQLError from "../Prospero.GraphQLError/index.js";
import * as Prospero_Http from "../Prospero.Http/index.js";
import * as Prospero_InputValue from "../Prospero.InputValue/index.js";
import * as Prospero_ResponseValue from "../Prospero.ResponseValue/index.js";
import * as Prospero_RootResolver from "../Prospero.RootResolver/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Test_Spec from "../Test.Spec/index.js";
import * as Test_Spec_Assertions from "../Test.Spec.Assertions/index.js";
import * as Yoga_Fastify_Fastify from "../Yoga.Fastify.Fastify/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var nameIsSymbol = {
    reflectSymbol: function () {
        return "name";
    }
};
var gqlSchemaArgsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil);
var gqlSchemaGqlNameRecordGql = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlNameRecordGql({
    reflectSymbol: function () {
        return "Character";
    }
})()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "age";
    }
})(Prospero_Schema.gqlSchemaIntGqlNonNullGql)()(Prospero_Schema.gqlFieldArgs)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(nameIsSymbol)(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()());
var bind = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit);
var discard2 = /* #__PURE__ */ discard(/* #__PURE__ */ Test_Spec.bindSpecT(Data_Identity.bindIdentity));
var it = /* #__PURE__ */ Test_Spec.it(Data_Identity.monadIdentity)(Test_Spec.exampleMUnit);
var listen = /* #__PURE__ */ Yoga_Fastify_Fastify.listen();
var discard3 = /* #__PURE__ */ discard(Effect_Aff.bindAff);
var shouldEqual = /* #__PURE__ */ Test_Spec_Assertions.shouldEqual(Effect_Aff.monadThrowAff)(Data_Show.showString)(Data_Eq.eqString);
var runServerOm = /* #__PURE__ */ Yoga_Om.runOm()()()({})({
    exception: function (err) {
        return liftEffect(Effect_Exception.throwException(err));
    }
});
var httpPost = function (url) {
    return function (body) {
        return Promise_Aff.toAffE($foreign.httpPostImpl(url)(body));
    };
};
var bob = {
    name: "Bob",
    age: 25
};
var assertContains = function (needle) {
    return function (haystack) {
        return Promise_Aff.toAffE($foreign.assertContainsImpl(needle)(haystack));
    };
};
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
    },
    hello: /* #__PURE__ */ pure("world")
};
var schema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ Prospero_Schema.gqlSchemaRecordGqlNonNull()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "character";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaRecordFunction()(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaybeGqlNullable(gqlSchemaGqlNameRecordGql)()))())()(/* #__PURE__ */ Prospero_Schema.gqlFieldArgsRecordFunctio()(gqlSchemaArgsCons))(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "characters";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchemaGqlNameRecordGql)))()(Prospero_Schema.gqlFieldArgsOm)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "hello";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaStringGqlNonNull))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()())()()()))(queries);

// Step 4: Wire up a Fastify POST /graphql endpoint
var startServer = /* #__PURE__ */ (function () {
    var handler = function (req) {
        return function (reply) {
            return bind(liftEffect(Yoga_Fastify_Fastify.body(req)))(function (bodyForeign) {
                if (bodyForeign instanceof Data_Maybe.Nothing) {
                    return bind(liftEffect(Yoga_Fastify_Fastify.status(400)(reply)))(function () {
                        return Yoga_Fastify_Fastify.sendJson(Foreign.unsafeToForeign({
                            errors: [ {
                                message: "Missing request body"
                            } ]
                        }))(reply);
                    });
                };
                if (bodyForeign instanceof Data_Maybe.Just) {
                    var decoded = Prospero_Http.decodeRequest(Prospero_ResponseValue.foreignToResponseValue(bodyForeign.value0));
                    if (decoded instanceof Data_Either.Left) {
                        return bind(liftEffect(Yoga_Fastify_Fastify.status(400)(reply)))(function () {
                            return Yoga_Fastify_Fastify.sendJson(Foreign.unsafeToForeign({
                                errors: [ {
                                    message: decoded.value0
                                } ]
                            }))(reply);
                        });
                    };
                    if (decoded instanceof Data_Either.Right) {
                        return bind(runServerOm(Prospero_Http.executeRequest(schema)(decoded.value0)))(function (resp) {
                            return Yoga_Fastify_Fastify.sendJson(Prospero_ResponseValue.responseValueToForeign(Prospero_GraphQLError.responseToResponseValue(resp)))(reply);
                        });
                    };
                    throw new Error("Failed pattern match at Test.Server (line 87, column 9 - line 93, column 88): " + [ decoded.constructor.name ]);
                };
                throw new Error("Failed pattern match at Test.Server (line 81, column 5 - line 93, column 88): " + [ bodyForeign.constructor.name ]);
            });
        };
    };
    return function __do() {
        var server = Yoga_Fastify_Fastify.fastify()({})();
        Yoga_Fastify_Fastify.post("/graphql")(handler)(server)();
        return server;
    };
})();

// ============================================================
// Integration tests
// ============================================================
var serverSpec = /* #__PURE__ */ Test_Spec.describe(Data_Identity.monadIdentity)("GraphQL Server (Fastify)")(/* #__PURE__ */ discard2(/* #__PURE__ */ it("serves a simple query")(/* #__PURE__ */ bind(/* #__PURE__ */ liftEffect(startServer))(function (server) {
    return bind(listen({
        port: 0
    })(server))(function (address) {
        return bind(httpPost(address + "/graphql")("{\"query\":\"{ hello }\"}"))(function (resp) {
            return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                return shouldEqual(resp)("{\"data\":{\"hello\":\"world\"}}");
            });
        });
    });
})))(function () {
    return discard2(it("serves a query with arguments")(bind(liftEffect(startServer))(function (server) {
        return bind(listen({
            port: 0
        })(server))(function (address) {
            return bind(httpPost(address + "/graphql")("{\"query\":\"{ character(name: \\\"Alice\\\") { name age } }\"}"))(function (resp) {
                return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                    return shouldEqual(resp)("{\"data\":{\"character\":{\"age\":30,\"name\":\"Alice\"}}}");
                });
            });
        });
    })))(function () {
        return discard2(it("serves a list query")(bind(liftEffect(startServer))(function (server) {
            return bind(listen({
                port: 0
            })(server))(function (address) {
                return bind(httpPost(address + "/graphql")("{\"query\":\"{ characters { name } }\"}"))(function (resp) {
                    return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                        return shouldEqual(resp)("{\"data\":{\"characters\":[{\"name\":\"Alice\"},{\"name\":\"Bob\"}]}}");
                    });
                });
            });
        })))(function () {
            return discard2(it("serves a query with variables")(bind(liftEffect(startServer))(function (server) {
                return bind(listen({
                    port: 0
                })(server))(function (address) {
                    return bind(httpPost(address + "/graphql")("{\"query\":\"query($n: String!) { character(name: $n) { name } }\",\"variables\":{\"n\":\"Bob\"}}"))(function (resp) {
                        return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                            return shouldEqual(resp)("{\"data\":{\"character\":{\"name\":\"Bob\"}}}");
                        });
                    });
                });
            })))(function () {
                return discard2(it("returns error for invalid query")(bind(liftEffect(startServer))(function (server) {
                    return bind(listen({
                        port: 0
                    })(server))(function (address) {
                        return bind(httpPost(address + "/graphql")("{\"query\":\"{ invalid !@# }\"}"))(function (resp) {
                            return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                                return assertContains("errors")(resp);
                            });
                        });
                    });
                })))(function () {
                    return it("serves introspection __typename")(bind(liftEffect(startServer))(function (server) {
                        return bind(listen({
                            port: 0
                        })(server))(function (address) {
                            return bind(httpPost(address + "/graphql")("{\"query\":\"{ __typename }\"}"))(function (resp) {
                                return discard3(Yoga_Fastify_Fastify.close(server))(function () {
                                    return shouldEqual(resp)("{\"data\":{\"__typename\":\"Query\"}}");
                                });
                            });
                        });
                    }));
                });
            });
        });
    });
}));
export {
    serverSpec
};
