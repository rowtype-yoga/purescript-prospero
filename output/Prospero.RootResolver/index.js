import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Data_Map_Internal from "../Data.Map.Internal/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Ord from "../Data.Ord/index.js";
import * as Prospero_Execution from "../Prospero.Execution/index.js";
import * as Prospero_Federation from "../Prospero.Federation/index.js";
import * as Prospero_Introspection from "../Prospero.Introspection/index.js";
import * as Prospero_Parser_AST from "../Prospero.Parser.AST/index.js";
import * as Prospero_ResponseValue from "../Prospero.ResponseValue/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Prospero_Step from "../Prospero.Step/index.js";
import * as Prospero_Types from "../Prospero.Types/index.js";
import * as Type_Proxy from "../Type.Proxy/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
var $$delete = /* #__PURE__ */ Data_Map_Internal["delete"](Data_Ord.ordString);
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var recordRowRecord = {};
var implTypeNilRow = {};
var implTypeConsGqlQueryUnit = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var implTypeConsGqlQueryRecor = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var stripIntrospection = function (schema) {
    var stripped = (function () {
        if (schema.queryStep instanceof Prospero_Step.ObjectStep) {
            return new Prospero_Step.ObjectStep(schema.queryStep.value0, $$delete("__schema")($$delete("__type")(schema.queryStep.value1)));
        };
        return schema.queryStep;
    })();
    return {
        query: schema.query,
        mutation: schema.mutation,
        subscription: schema.subscription,
        mutationStep: schema.mutationStep,
        subscriptionStep: schema.subscriptionStep,
        queryStep: stripped
    };
};
var withFederation = function (resolvers) {
    return function (schema) {
        return Prospero_Introspection.injectIntrospection(stripIntrospection(Prospero_Federation.injectFederation(resolvers)(schema)));
    };
};
var renameStep = function (name) {
    return function (v) {
        if (v instanceof Prospero_Step.ObjectStep) {
            return new Prospero_Step.ObjectStep(name, v.value1);
        };
        return v;
    };
};
var renameGqlType = function (name) {
    return function (v) {
        if (v instanceof Prospero_Types.NonNullType && v.value0 instanceof Prospero_Types.NamedType) {
            return new Prospero_Types.NonNullType(new Prospero_Types.NamedType({
                kind: v.value0.value0.kind,
                description: v.value0.value0.description,
                fields: v.value0.value0.fields,
                enumValues: v.value0.value0.enumValues,
                possibleTypes: v.value0.value0.possibleTypes,
                keys: v.value0.value0.keys,
                name: name
            }));
        };
        if (v instanceof Prospero_Types.NamedType) {
            return new Prospero_Types.NamedType({
                kind: v.value0.kind,
                description: v.value0.description,
                fields: v.value0.fields,
                enumValues: v.value0.enumValues,
                possibleTypes: v.value0.possibleTypes,
                keys: v.value0.keys,
                name: name
            });
        };
        return v;
    };
};
var withMutations = function (dictGqlSchema) {
    var toGqlType = Prospero_Schema.toGqlType(dictGqlSchema);
    var resolve = Prospero_Schema.resolve(dictGqlSchema);
    return function (mutations) {
        return function (schema) {
            return Prospero_Introspection.injectIntrospection((function () {
                var v = stripIntrospection(schema);
                return {
                    query: v.query,
                    subscription: v.subscription,
                    queryStep: v.queryStep,
                    subscriptionStep: v.subscriptionStep,
                    mutation: new Data_Maybe.Just(renameGqlType("Mutation")(toGqlType(Type_Proxy["Proxy"].value))),
                    mutationStep: new Data_Maybe.Just(renameStep("Mutation")(resolve(mutations)))
                };
            })());
        };
    };
};
var withSubscriptions = function (dictGqlSchema) {
    var toGqlType = Prospero_Schema.toGqlType(dictGqlSchema);
    var resolve = Prospero_Schema.resolve(dictGqlSchema);
    return function (subscriptions) {
        return function (schema) {
            return Prospero_Introspection.injectIntrospection((function () {
                var v = stripIntrospection(schema);
                return {
                    query: v.query,
                    mutation: v.mutation,
                    queryStep: v.queryStep,
                    mutationStep: v.mutationStep,
                    subscription: new Data_Maybe.Just(renameGqlType("Subscription")(toGqlType(Type_Proxy["Proxy"].value))),
                    subscriptionStep: new Data_Maybe.Just(renameStep("Subscription")(resolve(subscriptions)))
                };
            })());
        };
    };
};
var mkSchemaWithSubscriptions = function (dictGqlSchema) {
    var toGqlType = Prospero_Schema.toGqlType(dictGqlSchema);
    var resolve = Prospero_Schema.resolve(dictGqlSchema);
    return function (dictGqlSchema1) {
        var toGqlType1 = Prospero_Schema.toGqlType(dictGqlSchema1);
        var resolve1 = Prospero_Schema.resolve(dictGqlSchema1);
        return function (queries) {
            return function (subscriptions) {
                return Prospero_Introspection.injectIntrospection({
                    query: renameGqlType("Query")(toGqlType(Type_Proxy["Proxy"].value)),
                    mutation: Data_Maybe.Nothing.value,
                    subscription: new Data_Maybe.Just(renameGqlType("Subscription")(toGqlType1(Type_Proxy["Proxy"].value))),
                    queryStep: renameStep("Query")(resolve(queries)),
                    mutationStep: Data_Maybe.Nothing.value,
                    subscriptionStep: new Data_Maybe.Just(renameStep("Subscription")(resolve1(subscriptions)))
                });
            };
        };
    };
};
var mkSchemaWithMutations = function (dictGqlSchema) {
    var toGqlType = Prospero_Schema.toGqlType(dictGqlSchema);
    var resolve = Prospero_Schema.resolve(dictGqlSchema);
    return function (dictGqlSchema1) {
        var toGqlType1 = Prospero_Schema.toGqlType(dictGqlSchema1);
        var resolve1 = Prospero_Schema.resolve(dictGqlSchema1);
        return function (queries) {
            return function (mutations) {
                return Prospero_Introspection.injectIntrospection({
                    query: renameGqlType("Query")(toGqlType(Type_Proxy["Proxy"].value)),
                    mutation: new Data_Maybe.Just(renameGqlType("Mutation")(toGqlType1(Type_Proxy["Proxy"].value))),
                    subscription: Data_Maybe.Nothing.value,
                    queryStep: renameStep("Query")(resolve(queries)),
                    mutationStep: new Data_Maybe.Just(renameStep("Mutation")(resolve1(mutations))),
                    subscriptionStep: Data_Maybe.Nothing.value
                });
            };
        };
    };
};
var mkSchemaOpts = function (dictGqlSchema) {
    var toGqlType = Prospero_Schema.toGqlType(dictGqlSchema);
    var resolve = Prospero_Schema.resolve(dictGqlSchema);
    return function (opts) {
        return function (queries) {
            var base = {
                query: renameGqlType("Query")(toGqlType(Type_Proxy["Proxy"].value)),
                mutation: Data_Maybe.Nothing.value,
                subscription: Data_Maybe.Nothing.value,
                queryStep: renameStep("Query")(resolve(queries)),
                mutationStep: Data_Maybe.Nothing.value,
                subscriptionStep: Data_Maybe.Nothing.value
            };
            if (opts.introspection) {
                return Prospero_Introspection.injectIntrospection(base);
            };
            return base;
        };
    };
};
var mkSchemaFull = function (dictGqlSchema) {
    var toGqlType = Prospero_Schema.toGqlType(dictGqlSchema);
    var resolve = Prospero_Schema.resolve(dictGqlSchema);
    return function (dictGqlSchema1) {
        var toGqlType1 = Prospero_Schema.toGqlType(dictGqlSchema1);
        var resolve1 = Prospero_Schema.resolve(dictGqlSchema1);
        return function (dictGqlSchema2) {
            var toGqlType2 = Prospero_Schema.toGqlType(dictGqlSchema2);
            var resolve2 = Prospero_Schema.resolve(dictGqlSchema2);
            return function (queries) {
                return function (mutations) {
                    return function (subscriptions) {
                        return Prospero_Introspection.injectIntrospection({
                            query: renameGqlType("Query")(toGqlType(Type_Proxy["Proxy"].value)),
                            mutation: new Data_Maybe.Just(renameGqlType("Mutation")(toGqlType1(Type_Proxy["Proxy"].value))),
                            subscription: new Data_Maybe.Just(renameGqlType("Subscription")(toGqlType2(Type_Proxy["Proxy"].value))),
                            queryStep: renameStep("Query")(resolve(queries)),
                            mutationStep: new Data_Maybe.Just(renameStep("Mutation")(resolve1(mutations))),
                            subscriptionStep: new Data_Maybe.Just(renameStep("Subscription")(resolve2(subscriptions)))
                        });
                    };
                };
            };
        };
    };
};
var mkSchema$prime = function (dictGqlSchema) {
    return mkSchemaOpts(dictGqlSchema);
};
var mkSchema = function (dictGqlSchema) {
    return mkSchemaOpts(dictGqlSchema)({
        introspection: true
    });
};
var makeSchema = function () {
    return function () {
        return function () {
            return function (dictGqlSchema) {
                return mkSchemaOpts(dictGqlSchema)({
                    introspection: true
                });
            };
        };
    };
};
var executeQuery = function (schema) {
    return function (selections) {
        return Prospero_Execution.executeStep([  ])(selections)(schema.queryStep);
    };
};
var executeOperationWith = function (fieldWrappers) {
    return function (schema) {
        return function (op) {
            if (op.operationType instanceof Prospero_Parser_AST.Query) {
                return Prospero_Execution.executeStep(fieldWrappers)(op.selections)(schema.queryStep);
            };
            if (op.operationType instanceof Prospero_Parser_AST.Mutation) {
                if (schema.mutationStep instanceof Data_Maybe.Just) {
                    return Prospero_Execution.executeStep(fieldWrappers)(op.selections)(schema.mutationStep.value0);
                };
                if (schema.mutationStep instanceof Data_Maybe.Nothing) {
                    return pure(Prospero_ResponseValue.NullValue.value);
                };
                throw new Error("Failed pattern match at Prospero.RootResolver (line 193, column 15 - line 195, column 30): " + [ schema.mutationStep.constructor.name ]);
            };
            if (op.operationType instanceof Prospero_Parser_AST.Subscription) {
                if (schema.subscriptionStep instanceof Data_Maybe.Just) {
                    return Prospero_Execution.executeStep(fieldWrappers)(op.selections)(schema.subscriptionStep.value0);
                };
                if (schema.subscriptionStep instanceof Data_Maybe.Nothing) {
                    return pure(Prospero_ResponseValue.NullValue.value);
                };
                throw new Error("Failed pattern match at Prospero.RootResolver (line 196, column 19 - line 198, column 30): " + [ schema.subscriptionStep.constructor.name ]);
            };
            throw new Error("Failed pattern match at Prospero.RootResolver (line 191, column 48 - line 198, column 30): " + [ op.operationType.constructor.name ]);
        };
    };
};
var executeOperation = /* #__PURE__ */ executeOperationWith([  ]);
export {
    makeSchema,
    mkSchema,
    mkSchema$prime,
    mkSchemaOpts,
    mkSchemaWithMutations,
    mkSchemaWithSubscriptions,
    mkSchemaFull,
    withMutations,
    withSubscriptions,
    stripIntrospection,
    executeQuery,
    executeOperation,
    executeOperationWith,
    renameGqlType,
    renameStep,
    withFederation,
    recordRowRecord,
    implTypeNilRow,
    implTypeConsGqlQueryRecor,
    implTypeConsGqlQueryUnit
};
