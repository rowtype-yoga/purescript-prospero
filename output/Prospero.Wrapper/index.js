import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Data_DateTime_Instant from "../Data.DateTime.Instant/index.js";
import * as Data_Int from "../Data.Int/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Newtype from "../Data.Newtype/index.js";
import * as Data_Semigroup from "../Data.Semigroup/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_Time_Duration from "../Data.Time.Duration/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Console from "../Effect.Console/index.js";
import * as Effect_Now from "../Effect.Now/index.js";
import * as Prospero_GraphQLError from "../Prospero.GraphQLError/index.js";
import * as Prospero_Validation from "../Prospero.Validation/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
var show = /* #__PURE__ */ Data_Show.show(Data_Show.showInt);
var append1 = /* #__PURE__ */ Data_Semigroup.append(Data_Semigroup.semigroupArray);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit)(Yoga_Om.bindOm);
var delay = /* #__PURE__ */ Yoga_Om.delay(Yoga_Om.monadAffOm)(Data_Time_Duration.durationMilliseconds);
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var bind = /* #__PURE__ */ Control_Bind.bind(Yoga_Om.bindOm);
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Yoga_Om.monadEffectOm);
var un = /* #__PURE__ */ Data_Newtype.un();
var when = /* #__PURE__ */ Control_Applicative.when(Yoga_Om.applicativeOm);
var show1 = /* #__PURE__ */ Data_Show.show(Data_Show.showNumber);

// | Field wrapper: wraps individual field resolution
var FieldWrapper = /* #__PURE__ */ (function () {
    function FieldWrapper(value0) {
        this.value0 = value0;
    };
    FieldWrapper.create = function (value0) {
        return new FieldWrapper(value0);
    };
    return FieldWrapper;
})();

// | A collection of wrappers that can be applied to a schema
var WrapOverall = /* #__PURE__ */ (function () {
    function WrapOverall(value0) {
        this.value0 = value0;
    };
    WrapOverall.create = function (value0) {
        return new WrapOverall(value0);
    };
    return WrapOverall;
})();

// | A collection of wrappers that can be applied to a schema
var WrapParsing = /* #__PURE__ */ (function () {
    function WrapParsing(value0) {
        this.value0 = value0;
    };
    WrapParsing.create = function (value0) {
        return new WrapParsing(value0);
    };
    return WrapParsing;
})();

// | A collection of wrappers that can be applied to a schema
var WrapValidation = /* #__PURE__ */ (function () {
    function WrapValidation(value0) {
        this.value0 = value0;
    };
    WrapValidation.create = function (value0) {
        return new WrapValidation(value0);
    };
    return WrapValidation;
})();

// | A collection of wrappers that can be applied to a schema
var WrapExecution = /* #__PURE__ */ (function () {
    function WrapExecution(value0) {
        this.value0 = value0;
    };
    WrapExecution.create = function (value0) {
        return new WrapExecution(value0);
    };
    return WrapExecution;
})();

// | A collection of wrappers that can be applied to a schema
var WrapField = /* #__PURE__ */ (function () {
    function WrapField(value0) {
        this.value0 = value0;
    };
    WrapField.create = function (value0) {
        return new WrapField(value0);
    };
    return WrapField;
})();

// | A collection of wrappers that can be applied to a schema
var WrapIntrospection = /* #__PURE__ */ (function () {
    function WrapIntrospection(value0) {
        this.value0 = value0;
    };
    WrapIntrospection.create = function (value0) {
        return new WrapIntrospection(value0);
    };
    return WrapIntrospection;
})();
var wrapValidation = /* #__PURE__ */ (function () {
    return WrapValidation.create;
})();
var wrapParsing = /* #__PURE__ */ (function () {
    return WrapParsing.create;
})();
var wrapOverall = /* #__PURE__ */ (function () {
    return WrapOverall.create;
})();
var wrapIntrospection = /* #__PURE__ */ (function () {
    return WrapIntrospection.create;
})();
var wrapField = /* #__PURE__ */ (function () {
    return WrapField.create;
})();
var wrapExecution = /* #__PURE__ */ (function () {
    return WrapExecution.create;
})();

// | Pre-built wrapper: check depth, field count, and cost in a single pass
var validateLimits = function (schemaType) {
    return function (limits) {
        return new WrapValidation(function (inner) {
            return function (selections) {
                var metrics = Prospero_Validation.analyzeSelections(schemaType)(selections);
                var depthErrors = (function () {
                    if (limits.maxDepth instanceof Data_Maybe.Just && metrics.depth > limits.maxDepth.value0) {
                        return [ Prospero_GraphQLError.mkError("Query depth " + (show(metrics.depth) + (" exceeds maximum " + show(limits.maxDepth.value0)))) ];
                    };
                    return [  ];
                })();
                var fieldErrors = (function () {
                    if (limits.maxFields instanceof Data_Maybe.Just && metrics.fieldCount > limits.maxFields.value0) {
                        return [ Prospero_GraphQLError.mkError("Field count " + (show(metrics.fieldCount) + (" exceeds maximum " + show(limits.maxFields.value0)))) ];
                    };
                    return [  ];
                })();
                var costErrors = (function () {
                    if (limits.maxCost instanceof Data_Maybe.Just && metrics.cost > limits.maxCost.value0) {
                        return [ Prospero_GraphQLError.mkError("Query cost " + (show(metrics.cost) + (" exceeds maximum " + show(limits.maxCost.value0)))) ];
                    };
                    return [  ];
                })();
                return append1(depthErrors)(append1(fieldErrors)(append1(costErrors)(inner(selections))));
            };
        });
    };
};
var validateLimitsFor = function (schema) {
    return validateLimits(schema.query);
};

// | Pre-built wrapper: apply a timeout to execution (in milliseconds)
var timeout = function (ms) {
    return new WrapOverall(function (inner) {
        return function (queryStr) {
            return Yoga_Om.race([ inner(queryStr), discard(delay(Data_Int.toNumber(ms)))(function () {
                return pure(Prospero_GraphQLError.mkErrorResponse([ Prospero_GraphQLError.mkError("Query timed out after " + (show(ms) + "ms")) ]));
            }) ]);
        };
    });
};

// | Pre-built wrapper: reject queries with more than maxFields total fields
var maxFields = function (limit) {
    return new WrapValidation(function (inner) {
        return function (selections) {
            var count = Prospero_Validation.countFields(selections);
            var $22 = count > limit;
            if ($22) {
                return [ Prospero_GraphQLError.mkError("Field count " + (show(count) + (" exceeds maximum " + show(limit)))) ];
            };
            return inner(selections);
        };
    });
};

// | Pre-built wrapper: reject queries deeper than maxDepth
var maxDepth = function (limit) {
    return new WrapValidation(function (inner) {
        return function (selections) {
            var depth = Prospero_Validation.measureDepth(selections);
            var $23 = depth > limit;
            if ($23) {
                return [ Prospero_GraphQLError.mkError("Query depth " + (show(depth) + (" exceeds maximum " + show(limit)))) ];
            };
            return inner(selections);
        };
    });
};

// | Pre-built wrapper: reject queries exceeding a cost budget
var maxCost = function (schemaType) {
    return function (limit) {
        return new WrapValidation(function (inner) {
            return function (selections) {
                var metrics = Prospero_Validation.analyzeSelections(schemaType)(selections);
                var $24 = metrics.cost > limit;
                if ($24) {
                    return [ Prospero_GraphQLError.mkError("Query cost " + (show(metrics.cost) + (" exceeds maximum " + show(limit)))) ];
                };
                return inner(selections);
            };
        });
    };
};
var maxCostFor = function (schema) {
    return maxCost(schema.query);
};

// | Pre-built wrapper: log fields that take longer than a threshold (in milliseconds)
var logSlowFields = function (thresholdMs) {
    return new WrapField(new FieldWrapper(function (typeName) {
        return function (fieldName) {
            return function (action) {
                return bind(liftEffect(Effect_Now.now))(function (start) {
                    return bind(action)(function (result) {
                        return bind(liftEffect(Effect_Now.now))(function (end) {
                            var elapsed = un(Data_Time_Duration.Milliseconds)(Data_DateTime_Instant.unInstant(end)) - un(Data_Time_Duration.Milliseconds)(Data_DateTime_Instant.unInstant(start));
                            return discard(when(elapsed >= Data_Int.toNumber(thresholdMs))(liftEffect(Effect_Console.warn("Slow field: " + (typeName + ("." + (fieldName + (" took " + (show1(elapsed) + "ms")))))))))(function () {
                                return pure(result);
                            });
                        });
                    });
                });
            };
        };
    }));
};
export {
    WrapOverall,
    WrapParsing,
    WrapValidation,
    WrapExecution,
    WrapField,
    WrapIntrospection,
    FieldWrapper,
    wrapOverall,
    wrapParsing,
    wrapValidation,
    wrapExecution,
    wrapField,
    wrapIntrospection,
    maxDepth,
    maxFields,
    maxCost,
    maxCostFor,
    validateLimits,
    validateLimitsFor,
    timeout,
    logSlowFields
};
