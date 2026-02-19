import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Reader_Class from "../Control.Monad.Reader.Class/index.js";
import * as Prospero_Client from "../Prospero.Client/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
import * as Yoga_Om_Error from "../Yoga.Om.Error/index.js";
var partialSuccessIsSymbol = {
    reflectSymbol: function () {
        return "partialSuccess";
    }
};
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var bind = /* #__PURE__ */ Control_Bind.bind(Yoga_Om.bindOm);
var ask = /* #__PURE__ */ Control_Monad_Reader_Class.ask(Yoga_Om.monadAskOm);
var toOm = /* #__PURE__ */ Yoga_Om.toOm(Yoga_Om.toOmAff);
var runQuery = /* #__PURE__ */ Prospero_Client.runQuery()()()()();
var singletonVariantRecord = /* #__PURE__ */ Yoga_Om_Error.singletonVariantRecord()()();
var $$throw = /* #__PURE__ */ Yoga_Om["throw"](/* #__PURE__ */ singletonVariantRecord(partialSuccessIsSymbol))(Yoga_Om.monadThrowVariantExceptio);
var throw1 = /* #__PURE__ */ Yoga_Om["throw"](/* #__PURE__ */ singletonVariantRecord({
    reflectSymbol: function () {
        return "queryError";
    }
}))(Yoga_Om.monadThrowVariantExceptio);
var recoverPartialSuccess = /* #__PURE__ */ Yoga_Om.onError(partialSuccessIsSymbol)()(function (v) {
    return pure(v.data);
});
var query = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function (dictWriteForeign) {
                        var runQuery1 = runQuery(dictWriteForeign);
                        return function (dictReadForeign) {
                            var runQuery2 = runQuery1(dictReadForeign);
                            return function (dictIsSymbol) {
                                var runQuery3 = runQuery2(dictIsSymbol);
                                return bind(ask)(function (v) {
                                    return bind(toOm(runQuery3(v.url)({})))(function (result) {
                                        if (result instanceof Prospero_Client.Success) {
                                            return pure(result.value0);
                                        };
                                        if (result instanceof Prospero_Client.PartialSuccess) {
                                            return $$throw({
                                                partialSuccess: {
                                                    data: result.value0,
                                                    errors: result.value1
                                                }
                                            });
                                        };
                                        if (result instanceof Prospero_Client.Failure) {
                                            return throw1({
                                                queryError: result.value0
                                            });
                                        };
                                        throw new Error("Failed pattern match at Prospero.Om (line 33, column 3 - line 36, column 54): " + [ result.constructor.name ]);
                                    });
                                });
                            };
                        };
                    };
                };
            };
        };
    };
};
export {
    query,
    recoverPartialSuccess
};
