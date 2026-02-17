import * as $foreign from "./foreign.js";
import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Error_Class from "../Control.Monad.Error.Class/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Either from "../Data.Either/index.js";
import * as Data_HTTP_Method from "../Data.HTTP.Method/index.js";
import * as Data_List_Types from "../Data.List.Types/index.js";
import * as Data_Monoid from "../Data.Monoid/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Data_Symbol from "../Data.Symbol/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Fetch from "../Fetch/index.js";
import * as Fetch_Internal_Request from "../Fetch.Internal.Request/index.js";
import * as Fetch_Internal_RequestBody from "../Fetch.Internal.RequestBody/index.js";
import * as Foreign from "../Foreign/index.js";
import * as Type_Proxy from "../Type.Proxy/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
var writeJSON = /* #__PURE__ */ Yoga_JSON.writeJSON(/* #__PURE__ */ Yoga_JSON.writeForeignRecord()(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons({
    reflectSymbol: function () {
        return "query";
    }
})(Yoga_JSON.writeForeignString)(Yoga_JSON.writeForeignFieldsNilRowR)()()()));
var bind = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var fetch = /* #__PURE__ */ Fetch.fetch()()(/* #__PURE__ */ Fetch_Internal_Request.toCoreRequestOptionsRowRo()()(/* #__PURE__ */ Fetch_Internal_Request.toCoreRequestOptionsHelpe1(/* #__PURE__ */ Fetch_Internal_Request.toCoreRequestOptionsConve7(Fetch_Internal_RequestBody.toRequestBodyString))()()()({
    reflectSymbol: function () {
        return "body";
    }
})(/* #__PURE__ */ Fetch_Internal_Request.toCoreRequestOptionsHelpe1(/* #__PURE__ */ Fetch_Internal_Request.toCoreRequestOptionsConve8())()()()({
    reflectSymbol: function () {
        return "headers";
    }
})(/* #__PURE__ */ Fetch_Internal_Request.toCoreRequestOptionsHelpe1(Fetch_Internal_Request.toCoreRequestOptionsConve9)()()()({
    reflectSymbol: function () {
        return "method";
    }
})(Fetch_Internal_Request.toCoreRequestOptionsHelpe)()())()())()()));
var throwError = /* #__PURE__ */ Control_Monad_Error_Class.throwError(Effect_Aff.monadThrowAff);
var show = /* #__PURE__ */ Data_Show.show(/* #__PURE__ */ Data_List_Types.showNonEmptyList(Foreign.showForeignError));
var pure = /* #__PURE__ */ Control_Applicative.pure(Effect_Aff.applicativeAff);
var bind1 = /* #__PURE__ */ Control_Bind.bind(Control_Bind.bindArray);
var intercalate = /* #__PURE__ */ Data_Array.intercalate(Data_Monoid.monoidString);
var Selection = function (x) {
    return x;
};
var wrapResultMaybeMaybe = function () {
    return {};
};
var wrapResultGqlQuery = function () {
    return {};
};
var wrapResultArrayArray = function () {
    return {};
};
var wrapResult = {};
var unwrapFieldMaybe = function () {
    return {};
};
var unwrapFieldGqlQuery = function () {
    return {};
};
var unwrapFieldArray = function () {
    return {};
};
var unwrapField = {};
var skipSpacesGo$34$32$34 = function () {
    return {};
};
var skipSpacesGo = function () {
    return {};
};
var skipSpaces$34$34$34$34 = {};
var skipSpaces = function () {
    return function () {
        return {};
    };
};
var scalarResultStringString = {};
var scalarResultNumberNumber = {};
var scalarResultMaybeMaybe = function () {
    return {};
};
var scalarResultIntInt = {};
var scalarResultGqlQuery = function () {
    return {};
};
var scalarResultBooleanBoolea = {};
var scalarResult = {};
var recordRowRecord = {};
var parseGqlTrimmed$34$34Nil = {};
var parseGqlTrimmed = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo$34$125$34Cons = function () {
    return function () {
        return {};
    };
};

// Close brace empty acc
var parseGqlNestedGo$34$125$34$34$34 = {};
var parseGqlNestedGo$34$123$34 = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function () {
                        return function () {
                            return function () {
                                return function () {
                                    return function () {
                                        return {};
                                    };
                                };
                            };
                        };
                    };
                };
            };
        };
    };
};
var parseGqlNestedGo$34$44$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo$34$34 = undefined;
var parseGqlNestedGo$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlNestedContinue$34$34 = undefined;
var parseGqlNestedContinue = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAfterSpaceB = function () {
    return function () {
        return function () {
            return function () {
                return {};
            };
        };
    };
};
var parseGqlNestedAfterSpaceB1 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAfterSpaceB2 = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function () {
                        return function () {
                            return function () {
                                return function () {
                                    return function () {
                                        return {};
                                    };
                                };
                            };
                        };
                    };
                };
            };
        };
    };
};
var parseGqlNestedAfterSpaceB3 = function () {
    return function () {
        return {};
    };
};

// Close brace empty acc
var parseGqlNestedAfterSpaceB4 = {};
var parseGqlNestedAfterSpace$34 = undefined;
var parseGqlNestedAfterSpace$341 = undefined;
var parseGqlNestedAfterSpace = function () {
    return function () {
        return {};
    };
};
var parseGqlNested$34$34 = undefined;
var parseGqlNested = function () {
    return function () {
        return {};
    };
};
var parseGqlGo$34$125$34 = undefined;
var parseGqlGo$34$123$34 = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function () {
                        return function () {
                            return function () {
                                return function () {
                                    return function () {
                                        return {};
                                    };
                                };
                            };
                        };
                    };
                };
            };
        };
    };
};
var parseGqlGo$34$44$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlGo$34$34Cons = function () {
    return function () {
        return function () {
            return {};
        };
    };
};

// Space
var parseGqlGo$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlGo = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlContinue$34$34 = {};
var parseGqlContinue = function () {
    return function () {
        return {};
    };
};
var parseGqlAfterSpaceByHead$34 = function () {
    return function () {
        return {};
    };
};

// Open brace: nested
var parseGqlAfterSpaceByHead$341 = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function () {
                        return function () {
                            return function () {
                                return function () {
                                    return function () {
                                        return {};
                                    };
                                };
                            };
                        };
                    };
                };
            };
        };
    };
};
var parseGqlAfterSpaceByHead = function () {
    return function () {
        return function () {
            return function () {
                return {};
            };
        };
    };
};
var parseGqlAfterSpace$34$34Cons = function () {
    return function () {
        return {};
    };
};
var parseGqlAfterSpace$34$34$34$34 = {};
var parseGqlAfterSpace = function () {
    return function () {
        return {};
    };
};
var parseGql$34$34Nil = {};
var parseGql = function () {
    return function () {
        return {};
    };
};
var findFieldNil = undefined;
var findFieldCons = function () {
    return {};
};
var findFieldCons1 = {};
var childRecordRecord$34Object$34 = {};
var childRecord = function () {
    return function () {
        return {};
    };
};
var runSelection = function (dictReadForeign) {
    var read = Yoga_JSON.read(dictReadForeign);
    return function (url) {
        return function (v) {
            var body = writeJSON({
                query: "query " + v
            });
            return bind(fetch(url)({
                method: Data_HTTP_Method.POST.value,
                body: body,
                headers: {
                    "Content-Type": "application/json"
                }
            }))(function (v1) {
                return bind(v1.json)(function (foreign_) {
                    var v2 = read(foreign_);
                    if (v2 instanceof Data_Either.Left) {
                        return throwError(Effect_Exception.error(show(v2.value0)));
                    };
                    if (v2 instanceof Data_Either.Right) {
                        return pure(v2.value0.data);
                    };
                    throw new Error("Failed pattern match at Prospero.Client (line 76, column 3 - line 78, column 62): " + [ v2.constructor.name ]);
                });
            });
        };
    };
};
var renderArgs = function (dictWriteForeign) {
    var $152 = Yoga_JSON.writeJSON(dictWriteForeign);
    return function ($153) {
        return $foreign.jsonToGraphQLArgs($152($153));
    };
};
var withArgs = function (dictWriteForeign) {
    var renderArgs1 = renderArgs(dictWriteForeign);
    return function (args) {
        return function (v) {
            return renderArgs1(args) + (" " + v);
        };
    };
};
var normalizeFieldList = function (s) {
    var words = bind1(Data_String_Common.split(",")(s))(Data_String_Common.split(" "));
    return intercalate(" ")(Data_Array.filter(function (v) {
        return v !== "";
    })(words));
};
var renderGql = function (dictIsSymbol) {
    var reflectSymbol = Data_Symbol.reflectSymbol(dictIsSymbol);
    return function (v) {
        var raw = reflectSymbol(Type_Proxy["Proxy"].value);
        return normalizeFieldList(raw);
    };
};
var query = function () {
    return function () {
        return function () {
            return function () {
                return function (dictIsSymbol) {
                    return "{ " + (renderGql(dictIsSymbol)(Type_Proxy["Proxy"].value) + " }");
                };
            };
        };
    };
};
var query1 = /* #__PURE__ */ query()()()();
var runQuery = function () {
    return function () {
        return function () {
            return function () {
                return function (dictReadForeign) {
                    var runSelection1 = runSelection(dictReadForeign);
                    return function (dictIsSymbol) {
                        var query2 = query1(dictIsSymbol);
                        return function (url) {
                            return runSelection1(url)(query2);
                        };
                    };
                };
            };
        };
    };
};
var select = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function (dictIsSymbol) {
                        return "{ " + (renderGql(dictIsSymbol)(Type_Proxy["Proxy"].value) + " }");
                    };
                };
            };
        };
    };
};
export {
    jsonToGraphQLArgs
} from "./foreign.js";
export {
    Selection,
    select,
    withArgs,
    renderArgs,
    query,
    runSelection,
    runQuery,
    renderGql,
    normalizeFieldList,
    recordRowRecord,
    parseGql$34$34Nil,
    parseGql,
    parseGqlTrimmed$34$34Nil,
    parseGqlTrimmed,
    parseGqlGo$34$32$34,
    parseGqlGo$34$44$34,
    parseGqlGo$34$123$34,
    parseGqlGo$34$125$34,
    parseGqlGo$34$34Cons,
    parseGqlGo,
    parseGqlAfterSpace$34$34$34$34,
    parseGqlAfterSpace$34$34Cons,
    parseGqlAfterSpace,
    parseGqlAfterSpaceByHead$341,
    parseGqlAfterSpaceByHead$34,
    parseGqlAfterSpaceByHead,
    parseGqlNested$34$34,
    parseGqlNested,
    parseGqlNestedGo$34$125$34$34$34,
    parseGqlNestedGo$34$125$34Cons,
    parseGqlNestedGo$34$32$34,
    parseGqlNestedGo$34$44$34,
    parseGqlNestedGo$34$123$34,
    parseGqlNestedGo$34$34,
    parseGqlNestedGo,
    parseGqlNestedAfterSpace$341,
    parseGqlNestedAfterSpace$34,
    parseGqlNestedAfterSpace,
    parseGqlNestedAfterSpaceB4,
    parseGqlNestedAfterSpaceB3,
    parseGqlNestedAfterSpaceB2,
    parseGqlNestedAfterSpaceB1,
    parseGqlNestedAfterSpaceB,
    parseGqlNestedContinue$34$34,
    parseGqlNestedContinue,
    parseGqlContinue$34$34,
    parseGqlContinue,
    findFieldNil,
    findFieldCons1,
    findFieldCons,
    unwrapFieldGqlQuery,
    unwrapFieldArray,
    unwrapFieldMaybe,
    unwrapField,
    childRecordRecord$34Object$34,
    childRecord,
    scalarResultStringString,
    scalarResultIntInt,
    scalarResultNumberNumber,
    scalarResultBooleanBoolea,
    scalarResultMaybeMaybe,
    scalarResultGqlQuery,
    scalarResult,
    wrapResultGqlQuery,
    wrapResultArrayArray,
    wrapResultMaybeMaybe,
    wrapResult,
    skipSpaces$34$34$34$34,
    skipSpaces,
    skipSpacesGo$34$32$34,
    skipSpacesGo
};
