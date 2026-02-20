import * as $foreign from "./foreign.js";
import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Error_Class from "../Control.Monad.Error.Class/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Array_NonEmpty from "../Data.Array.NonEmpty/index.js";
import * as Data_Either from "../Data.Either/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_HTTP_Method from "../Data.HTTP.Method/index.js";
import * as Data_List_Types from "../Data.List.Types/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Monoid from "../Data.Monoid/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Data_Symbol from "../Data.Symbol/index.js";
import * as Data_Unit from "../Data.Unit/index.js";
import * as Effect from "../Effect/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Aff_AVar from "../Effect.Aff.AVar/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Fetch from "../Fetch/index.js";
import * as Fetch_Internal_Request from "../Fetch.Internal.Request/index.js";
import * as Fetch_Internal_RequestBody from "../Fetch.Internal.RequestBody/index.js";
import * as Foreign from "../Foreign/index.js";
import * as Prospero_Client_GqlUnion from "../Prospero.Client.GqlUnion/index.js";
import * as Prospero_Client_WebSocket from "../Prospero.Client.WebSocket/index.js";
import * as Ref_Lifted from "../Ref.Lifted/index.js";
import * as Type_Proxy from "../Type.Proxy/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
var writeForeignRecord = /* #__PURE__ */ Yoga_JSON.writeForeignRecord();
var writeForeignRecord1 = /* #__PURE__ */ writeForeignRecord(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons({
    reflectSymbol: function () {
        return "query";
    }
})(Yoga_JSON.writeForeignString)(Yoga_JSON.writeForeignFieldsNilRowR)()()());
var writeJSON = /* #__PURE__ */ Yoga_JSON.writeJSON(writeForeignRecord1);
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
var bind1 = /* #__PURE__ */ Control_Bind.bind(Data_Maybe.bindMaybe);
var readForeignRecord = /* #__PURE__ */ Yoga_JSON.readForeignRecord();
var typeIsSymbol = {
    reflectSymbol: function () {
        return "type";
    }
};
var readJSON_ = /* #__PURE__ */ Yoga_JSON.readJSON_(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(typeIsSymbol)(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()()));
var payloadIsSymbol = {
    reflectSymbol: function () {
        return "payload";
    }
};
var readForeignFieldsCons = /* #__PURE__ */ Yoga_JSON.readForeignFieldsCons(payloadIsSymbol);
var readJSON_1 = /* #__PURE__ */ Yoga_JSON.readJSON_(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(Yoga_JSON.readForeignForeign)(Yoga_JSON.readForeignFieldsNilRowRo)()()));
var readJSON_2 = /* #__PURE__ */ Yoga_JSON.readJSON_(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ readForeignFieldsCons(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "message";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())))(Yoga_JSON.readForeignFieldsNilRowRo)()()));
var bind2 = /* #__PURE__ */ Control_Bind.bind(Control_Bind.bindArray);
var intercalate = /* #__PURE__ */ Data_Array.intercalate(Data_Monoid.monoidString);
var $$new = /* #__PURE__ */ Ref_Lifted["new"](Effect_Aff.monadEffectAff);
var read = /* #__PURE__ */ Ref_Lifted.read(Effect_Class.monadEffectEffect);
var writeForeignFieldsCons = /* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons(typeIsSymbol)(Yoga_JSON.writeForeignString)(Yoga_JSON.writeForeignFieldsNilRowR)()()();
var writeJSON1 = /* #__PURE__ */ Yoga_JSON.writeJSON(/* #__PURE__ */ writeForeignRecord(writeForeignFieldsCons));
var $$void = /* #__PURE__ */ Data_Functor["void"](Effect_Aff.functorAff);
var pure1 = /* #__PURE__ */ Control_Applicative.pure(Effect.applicativeEffect);
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit);
var discard1 = /* #__PURE__ */ discard(Effect_Aff.bindAff);
var write = /* #__PURE__ */ Ref_Lifted.write(Effect_Aff.monadEffectAff);
var writeForeignFieldsCons1 = /* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons({
    reflectSymbol: function () {
        return "id";
    }
})(Yoga_JSON.writeForeignString);
var writeJSON2 = /* #__PURE__ */ Yoga_JSON.writeJSON(/* #__PURE__ */ writeForeignRecord(/* #__PURE__ */ writeForeignFieldsCons1(/* #__PURE__ */ Yoga_JSON.writeForeignFieldsCons(payloadIsSymbol)(writeForeignRecord1)(writeForeignFieldsCons)()()())()()()));
var writeJSON3 = /* #__PURE__ */ Yoga_JSON.writeJSON(/* #__PURE__ */ writeForeignRecord(/* #__PURE__ */ writeForeignFieldsCons1(writeForeignFieldsCons)()()()));
var ConnectionAck = /* #__PURE__ */ (function () {
    function ConnectionAck() {

    };
    ConnectionAck.value = new ConnectionAck();
    return ConnectionAck;
})();
var Next = /* #__PURE__ */ (function () {
    function Next(value0) {
        this.value0 = value0;
    };
    Next.create = function (value0) {
        return new Next(value0);
    };
    return Next;
})();
var ServerError = /* #__PURE__ */ (function () {
    function ServerError(value0) {
        this.value0 = value0;
    };
    ServerError.create = function (value0) {
        return new ServerError(value0);
    };
    return ServerError;
})();
var ServerComplete = /* #__PURE__ */ (function () {
    function ServerComplete() {

    };
    ServerComplete.value = new ServerComplete();
    return ServerComplete;
})();
var Selection = function (x) {
    return x;
};
var Success = /* #__PURE__ */ (function () {
    function Success(value0) {
        this.value0 = value0;
    };
    Success.create = function (value0) {
        return new Success(value0);
    };
    return Success;
})();
var PartialSuccess = /* #__PURE__ */ (function () {
    function PartialSuccess(value0, value1) {
        this.value0 = value0;
        this.value1 = value1;
    };
    PartialSuccess.create = function (value0) {
        return function (value1) {
            return new PartialSuccess(value0, value1);
        };
    };
    return PartialSuccess;
})();
var Failure = /* #__PURE__ */ (function () {
    function Failure(value0) {
        this.value0 = value0;
    };
    Failure.create = function (value0) {
        return new Failure(value0);
    };
    return Failure;
})();
var wrapResultSubscription = function () {
    return {};
};
var wrapResultRecordFunction = function () {
    return {};
};
var wrapResultQuery = function () {
    return {};
};
var wrapResultOm = function () {
    return {};
};
var wrapResultMutation = function () {
    return {};
};
var wrapResultMaybeMaybe = function () {
    return {};
};
var wrapResultArrayArray = function () {
    return {};
};
var wrapResult = {};
var unwrapFieldSubscription = function () {
    return {};
};
var unwrapFieldRecordFunction = function () {
    return {};
};
var unwrapFieldQuery = function () {
    return {};
};
var unwrapFieldOm = function () {
    return {};
};
var unwrapFieldMutation = function () {
    return {};
};
var unwrapFieldMaybe = function () {
    return {};
};
var unwrapFieldArray = function () {
    return {};
};
var unwrapField = {};
var unionResultConsNil = {};
var unionResultConsConsGqlUni = function () {
    return {};
};
var skipSpacesGo$34$bslashx0d$34 = function () {
    return {};
};
var skipSpacesGo$34$bslashx0a$34 = function () {
    return {};
};
var skipSpacesGo$34$bslashx09$34 = function () {
    return {};
};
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
var skipOnKeyword2$34n$34 = function () {
    return {};
};
var skipOnKeyword2 = undefined;
var skipOnKeyword1$34o$34 = function () {
    return function () {
        return {};
    };
};
var skipOnKeyword1 = undefined;
var skipOnKeyword$34$34 = undefined;
var skipOnKeyword = function () {
    return function () {
        return {};
    };
};
var skipDotDotOn2$34$dot$34 = function () {
    return function () {
        return {};
    };
};
var skipDotDotOn2 = undefined;
var skipDotDotOn1$34$dot$34 = function () {
    return function () {
        return {};
    };
};
var skipDotDotOn1 = undefined;
var skipDotDotOn$34$34 = undefined;
var skipDotDotOn = function () {
    return function () {
        return {};
    };
};
var scalarResultSubscription = function () {
    return {};
};
var scalarResultStringString = {};
var scalarResultRecordFunctio = function () {
    return {};
};
var scalarResultQuery = function () {
    return {};
};
var scalarResultOm = function () {
    return {};
};
var scalarResultNumberNumber = {};
var scalarResultMutation = function () {
    return {};
};
var scalarResultMaybeMaybe = function () {
    return {};
};
var scalarResultIntInt = {};
var scalarResultBooleanBoolea = {};
var scalarResult = {};
var recordRowRecord = {};

// Close brace: done
var parseGqlUnionNestedGo$34$125$34 = {};
var parseGqlUnionNestedGo$34$bslashx0 = function () {
    return function () {
        return {};
    };
};
var parseGqlUnionNestedGo$34$bslashx01 = function () {
    return function () {
        return {};
    };
};
var parseGqlUnionNestedGo$34$bslashx02 = function () {
    return function () {
        return {};
    };
};
var parseGqlUnionNestedGo$34$dot$34 = function () {
    return function () {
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
};
var parseGqlUnionNestedGo$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlUnionNestedGo = undefined;
var parseGqlUnionNested$34$34 = undefined;
var parseGqlUnionNested = function () {
    return function () {
        return {};
    };
};
var parseGqlUnionBraceGo$34$123$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlUnionBraceGo = undefined;
var parseGqlUnionBrace$34$34 = undefined;
var parseGqlUnionBrace = function () {
    return function () {
        return {};
    };
};
var parseGqlTrimmed$34$34NilNil = {};
var parseGqlTrimmed = function () {
    return function () {
        return {};
    };
};
var parseGqlSkipStringBodyGo$34 = function () {
    return function () {
        return {};
    };
};

// Closing quote
var parseGqlSkipStringBodyGo$341 = {};
var parseGqlSkipStringBodyGo = function () {
    return {};
};
var parseGqlSkipStringBody$34$34 = undefined;
var parseGqlSkipStringBody = function () {
    return function () {
        return {};
    };
};
var parseGqlParamNameGo$34$44$34 = function () {
    return function () {
        return function () {
            return {};
        };
    };
};

// ")" ends param name and arg list
var parseGqlParamNameGo$34$41$34Con = function () {
    return {};
};
var parseGqlParamNameGo$34$34 = undefined;
var parseGqlParamNameGo$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlParamNameGo = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlParamName$34$34 = undefined;
var parseGqlParamName = function () {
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
                            return {};
                        };
                    };
                };
            };
        };
    };
};
var parseGqlNestedGo$34$bslashx0d$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo$34$bslashx0a$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo$34$bslashx09$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo$34$colon$34 = function () {
    return function () {
        return function () {
            return function () {
                return {};
            };
        };
    };
};
var parseGqlNestedGo$34$44$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedGo$34$40$34 = function () {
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
var parseGqlNestedAliasedFiel = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlNestedAliasedFiel1 = undefined;
var parseGqlNestedAliasedFiel2 = function () {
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
var parseGqlNestedAliasedFiel3 = function () {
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
var parseGqlNestedAliasedFiel4 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAliasedFiel5 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAliasedFiel6 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAliasedFiel7 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAliasedFiel8 = function () {
    return function () {
        return {};
    };
};

// Close brace: emit scalar with alias, done
var parseGqlNestedAliasedFiel9 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAliasedAfte = function () {
    return function () {
        return {};
    };
};

// End of string: unclosed
var parseGqlNestedAliasedAfte1 = undefined;
var parseGqlNestedAliasedAfte2 = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlNestedAliasedAfte3 = function () {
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
var parseGqlNestedAliasedAfte4 = function () {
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

// Close brace: emit scalar with alias
var parseGqlNestedAliasedAfte5 = function () {
    return function () {
        return {};
    };
};
var parseGqlNestedAliasedAfte6 = function () {
    return function () {
        return {};
    };
};

// End of string: unclosed
var parseGqlNestedAliasedAfte7 = undefined;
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
                            return {};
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
var parseGqlNestedAfterArgs$34$34 = undefined;
var parseGqlNestedAfterArgs = function () {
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
var parseGqlLiteralSkip$34$bslashx0d$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlLiteralSkip$34$bslashx0a$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlLiteralSkip$34$bslashx09$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlLiteralSkip$34$44$34 = function () {
    return function () {
        return {};
    };
};

// ")": end of arg list
var parseGqlLiteralSkip$34$41$34 = {};
var parseGqlLiteralSkip$34$34 = undefined;
var parseGqlLiteralSkip$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlLiteralSkip = function () {
    return function () {
        return {};
    };
};
var parseGqlLiteralSepHead$34$44$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlLiteralSepHead$34$41$34 = {};
var parseGqlLiteralSepHead = undefined;
var parseGqlLiteralSep$34$34 = undefined;
var parseGqlLiteralSep = function () {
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
                            return {};
                        };
                    };
                };
            };
        };
    };
};
var parseGqlGo$34$bslashx0d$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlGo$34$bslashx0a$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlGo$34$bslashx09$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlGo$34$colon$34 = function () {
    return function () {
        return function () {
            return function () {
                return {};
            };
        };
    };
};
var parseGqlGo$34$44$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlGo$34$40$34 = function () {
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
var parseGqlGo$34$34Cons = function () {
    return function () {
        return function () {
            return {};
        };
    };
};

// Whitespace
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
var parseGqlChildByKindUnitRe = function () {
    return function () {
        return function () {
            return {};
        };
    };
};

// Union child: parse fragment spreads; single branch unwraps, multiple branches produce GqlUnion
var parseGqlChildByKindUnion = function () {
    return function () {
        return function () {
            return function () {
                return {};
            };
        };
    };
};
var parseGqlChildByKindRecord = function () {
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
var parseGqlChild = function () {
    return function () {
        return {};
    };
};
var parseGqlArgsStart$34$34 = undefined;
var parseGqlArgsStart = function () {
    return function () {
        return {};
    };
};
var parseGqlArgsGo$34$bslashx0d$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlArgsGo$34$bslashx0a$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlArgsGo$34$bslashx09$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlArgsGo$34$colon$34 = function () {
    return function () {
        return {};
    };
};

// ) with empty acc: empty arg list
var parseGqlArgsGo$34$41$34$34$34 = {};
var parseGqlArgsGo$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlArgsGo = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlArgsColon$34$34 = undefined;
var parseGqlArgsColon = function () {
    return function () {
        return {};
    };
};
var parseGqlArgs$34$34 = undefined;
var parseGqlArgs = function () {
    return function () {
        return {};
    };
};
var parseGqlArgValueHead$34$bslash$34$34 = function () {
    return function () {
        return function () {
            return function () {
                return {};
            };
        };
    };
};

// "$": variable reference
var parseGqlArgValueHead$34$dollar$34 = function () {
    return {};
};
var parseGqlArgValueHead = function () {
    return function () {
        return {};
    };
};
var parseGqlArgValue$34$34 = undefined;
var parseGqlArgValue = function () {
    return function () {
        return {};
    };
};
var parseGqlArgSepHead$34$44$34 = function () {
    return function () {
        return function () {
            return {};
        };
    };
};

// ")" ends arg list
var parseGqlArgSepHead$34$41$34Cons = function () {
    return {};
};
var parseGqlArgSepHead = undefined;
var parseGqlArgSep$34$34 = undefined;
var parseGqlArgSep = function () {
    return function () {
        return {};
    };
};
var parseGqlAliasedFieldGo$34$123$34 = function () {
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
var parseGqlAliasedFieldGo$34$bslashx = function () {
    return function () {
        return {};
    };
};
var parseGqlAliasedFieldGo$34$bslashx1 = function () {
    return function () {
        return {};
    };
};
var parseGqlAliasedFieldGo$34$bslashx2 = function () {
    return function () {
        return {};
    };
};
var parseGqlAliasedFieldGo$34$40$34 = function () {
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
var parseGqlAliasedFieldGo$34$34C = function () {
    return function () {
        return function () {
            return {};
        };
    };
};

// Whitespace: field name done, check what follows
var parseGqlAliasedFieldGo$34$32$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlAliasedFieldGo = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlAliasedAfterSpace = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseGqlAliasedAfterSpace1 = function () {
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

// Open brace: nested
var parseGqlAliasedAfterSpace2 = function () {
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
var parseGqlAliasedAfterSpace3 = function () {
    return function () {
        return {};
    };
};

// End of string: emit scalar
var parseGqlAliasedAfterSpace4 = function () {
    return function () {
        return {};
    };
};

// End of string: scalar
var parseGqlAliasedAfterArgs$34 = function () {
    return function () {
        return {};
    };
};
var parseGqlAliasedAfterArgs = function () {
    return function () {
        return {};
    };
};
var parseGqlAfterSpaceByHead$34 = function () {
    return function () {
        return {};
    };
};

// Open brace: nested (object or union)
var parseGqlAfterSpaceByHead$341 = function () {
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

// End of string: scalar field
var parseGqlAfterArgs$34$34Cons = function () {
    return function () {
        return {};
    };
};
var parseGqlAfterArgs = function () {
    return function () {
        return {};
    };
};
var parseGql$34$34NilNil = {};
var parseGql = function () {
    return function () {
        return {};
    };
};
var parseFragmentTypeNameGo$34$123 = function () {
    return {};
};
var parseFragmentTypeNameGo$34$bslash = {};
var parseFragmentTypeNameGo$34$bslash1 = {};
var parseFragmentTypeNameGo$34$bslash2 = {};
var parseFragmentTypeNameGo$34$34 = function () {
    return {};
};

// Whitespace: type name done, rest is remainder
var parseFragmentTypeNameGo$34$32 = {};
var parseFragmentTypeNameGo = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var parseFragmentTypeName$34$34 = undefined;
var parseFragmentTypeName = function () {
    return function () {
        return {};
    };
};
var lowercaseFirst = function () {
    return function () {
        return function () {
            return {};
        };
    };
};
var lowercaseChar$34Z$34$34z$34 = {};
var lowercaseChar$34Y$34$34y$34 = {};
var lowercaseChar$34X$34$34x$34 = {};
var lowercaseChar$34W$34$34w$34 = {};
var lowercaseChar$34V$34$34v$34 = {};
var lowercaseChar$34U$34$34u$34 = {};
var lowercaseChar$34T$34$34t$34 = {};
var lowercaseChar$34S$34$34s$34 = {};
var lowercaseChar$34R$34$34r$34 = {};
var lowercaseChar$34Q$34$34q$34 = {};
var lowercaseChar$34P$34$34p$34 = {};
var lowercaseChar$34O$34$34o$34 = {};
var lowercaseChar$34N$34$34n$34 = {};
var lowercaseChar$34M$34$34m$34 = {};
var lowercaseChar$34L$34$34l$34 = {};
var lowercaseChar$34K$34$34k$34 = {};
var lowercaseChar$34J$34$34j$34 = {};
var lowercaseChar$34I$34$34i$34 = {};
var lowercaseChar$34H$34$34h$34 = {};
var lowercaseChar$34G$34$34g$34 = {};
var lowercaseChar$34F$34$34f$34 = {};
var lowercaseChar$34E$34$34e$34 = {};
var lowercaseChar$34D$34$34d$34 = {};
var lowercaseChar$34C$34$34c$34 = {};
var lowercaseChar$34B$34$34b$34 = {};
var lowercaseChar$34A$34$34a$34 = {};
var lowercaseChar = {};
var findVariantMemberNil = undefined;
var findVariantMemberCons = function () {
    return {};
};
var findVariantMemberCons1 = {};
var findFieldNil = undefined;
var findFieldCons = function () {
    return {};
};
var findFieldCons1 = {};
var findArgNil = undefined;
var findArgCons = function () {
    return {};
};
var findArgCons1 = {};
var extractArgsSubscriptionRo = {};
var extractArgsRow = {};
var extractArgsQueryUnitRow = {};
var extractArgsQueryRecord = {};
var extractArgsMutationUnitRo = {};
var extractArgsMutationRecord = {};
var childRecordRecord$34Object$34 = {};
var childRecord = function () {
    return function () {
        return {};
    };
};
var childKindRecordUnit = {};
var childKind = function () {
    return {};
};
var assertNonEmpty$34$34 = undefined;
var assertNonEmpty = {};
var runSelectionWith = function (dictReadForeign) {
    var read1 = Yoga_JSON.read(dictReadForeign);
    return function (dictWriteForeign) {
        return function (prefix) {
            return function (url) {
                return function (params) {
                    return function (v) {
                        var body = writeJSON({
                            query: prefix + (" " + $foreign.substituteParams(v)(params))
                        });
                        return bind(fetch(url)({
                            method: Data_HTTP_Method.POST.value,
                            body: body,
                            headers: {
                                "Content-Type": "application/json"
                            }
                        }))(function (v1) {
                            return bind(v1.json)(function (foreign_) {
                                var v2 = read1(foreign_);
                                if (v2 instanceof Data_Either.Left) {
                                    return throwError(Effect_Exception.error(show(v2.value0)));
                                };
                                if (v2 instanceof Data_Either.Right) {
                                    return pure((function () {
                                        var v3 = bind1(v2.value0.errors)(Data_Array_NonEmpty.fromArray);
                                        if (v2.value0.data instanceof Data_Maybe.Just && v3 instanceof Data_Maybe.Nothing) {
                                            return new Success(v2.value0.data.value0);
                                        };
                                        if (v2.value0.data instanceof Data_Maybe.Just && v3 instanceof Data_Maybe.Just) {
                                            return new PartialSuccess(v2.value0.data.value0, v3.value0);
                                        };
                                        if (v2.value0.data instanceof Data_Maybe.Nothing && v3 instanceof Data_Maybe.Just) {
                                            return new Failure(v3.value0);
                                        };
                                        if (v2.value0.data instanceof Data_Maybe.Nothing && v3 instanceof Data_Maybe.Nothing) {
                                            return new Failure(Data_Array_NonEmpty.singleton({
                                                message: "No data returned"
                                            }));
                                        };
                                        throw new Error("Failed pattern match at Prospero.Client (line 120, column 12 - line 124, column 94): " + [ v2.value0.data.constructor.name, v3.constructor.name ]);
                                    })());
                                };
                                throw new Error("Failed pattern match at Prospero.Client (line 117, column 3 - line 124, column 94): " + [ v2.constructor.name ]);
                            });
                        });
                    };
                };
            };
        };
    };
};
var runSelection = function (dictReadForeign) {
    var runSelectionWith1 = runSelectionWith(dictReadForeign);
    return function (dictWriteForeign) {
        return runSelectionWith1(dictWriteForeign)("query");
    };
};
var runMutationSelection = function (dictReadForeign) {
    var runSelectionWith1 = runSelectionWith(dictReadForeign);
    return function (dictWriteForeign) {
        return runSelectionWith1(dictWriteForeign)("mutation");
    };
};
var renderArgs = function (dictWriteForeign) {
    var $493 = Yoga_JSON.writeJSON(dictWriteForeign);
    return function ($494) {
        return $foreign.jsonToGraphQLArgs($493($494));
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
var recoverPartialSuccess = function (v) {
    if (v instanceof Success) {
        return new Data_Maybe.Just({
            result: v.value0,
            errors: [  ]
        });
    };
    if (v instanceof PartialSuccess) {
        return new Data_Maybe.Just({
            result: v.value0,
            errors: Data_Array_NonEmpty.toArray(v.value1)
        });
    };
    if (v instanceof Failure) {
        return Data_Maybe.Nothing.value;
    };
    throw new Error("Failed pattern match at Prospero.Client (line 45, column 1 - line 45, column 110): " + [ v.constructor.name ]);
};
var parseServerMessage = function (str) {
    return bind1(readJSON_(str))(function (v) {
        if (v.type === "connection_ack") {
            return new Data_Maybe.Just(ConnectionAck.value);
        };
        if (v.type === "next") {
            return bind1(readJSON_1(str))(function (v1) {
                return new Data_Maybe.Just(new Next(v1.payload));
            });
        };
        if (v.type === "error") {
            return bind1(readJSON_2(str))(function (v1) {
                var v2 = Data_Array.head(v1.payload);
                if (v2 instanceof Data_Maybe.Just) {
                    return new Data_Maybe.Just(new ServerError(v2.value0.message));
                };
                if (v2 instanceof Data_Maybe.Nothing) {
                    return new Data_Maybe.Just(new ServerError("Unknown error"));
                };
                throw new Error("Failed pattern match at Prospero.Client (line 235, column 7 - line 237, column 54): " + [ v2.constructor.name ]);
            });
        };
        if (v.type === "complete") {
            return new Data_Maybe.Just(ServerComplete.value);
        };
        return Data_Maybe.Nothing.value;
    });
};
var normalizeFieldList = function (s) {
    var words = bind2(Data_String_Common.split(",")(s))(Data_String_Common.split(" "));
    return intercalate(" ")(Data_Array.filter(function (v) {
        return v !== "";
    })(words));
};
var renderGql = function (dictIsSymbol) {
    var reflectSymbol = Data_Symbol.reflectSymbol(dictIsSymbol);
    return function (v) {
        var raw = reflectSymbol(Type_Proxy["Proxy"].value);
        return $foreign.injectTypename(normalizeFieldList(raw));
    };
};
var selection = function () {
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
var selection1 = /* #__PURE__ */ selection()()()()();
var runQuery = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function (dictWriteForeign) {
                        return function (dictReadForeign) {
                            var runSelection1 = runSelection(dictReadForeign)(dictWriteForeign);
                            return function (dictIsSymbol) {
                                var selection2 = selection1(dictIsSymbol);
                                return function (url) {
                                    return function (params) {
                                        return runSelection1(url)(params)(selection2);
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
var subscriptionSelection = function () {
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
var subscriptionSelection1 = /* #__PURE__ */ subscriptionSelection()()()()();
var subscribe = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function (dictWriteForeign) {
                        return function (dictReadForeign) {
                            var read1 = Yoga_JSON.read(dictReadForeign);
                            return function (dictIsSymbol) {
                                var subscriptionSelection2 = subscriptionSelection1(dictIsSymbol);
                                return function (url) {
                                    return function (params) {
                                        return function (callback) {
                                            var query = "subscription " + $foreign.substituteParams(subscriptionSelection2)(params);
                                            return bind(Effect_Aff_AVar.empty)(function (ackVar) {
                                                return bind($$new(Data_Unit.unit))(function (wsRef) {
                                                    var onOpen = function __do() {
                                                        var ws = read(wsRef)();
                                                        return Prospero_Client_WebSocket.send(ws)(writeJSON1({
                                                            type: "connection_init"
                                                        }))();
                                                    };
                                                    var onMessage = function (msg) {
                                                        var v1 = parseServerMessage(msg);
                                                        if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof ConnectionAck) {
                                                            return Effect_Aff.launchAff_($$void(Effect_Aff_AVar.tryPut(Data_Unit.unit)(ackVar)));
                                                        };
                                                        if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Next) {
                                                            var v2 = read1(v1.value0.value0);
                                                            if (v2 instanceof Data_Either.Right) {
                                                                return callback(new Success(v2.value0));
                                                            };
                                                            if (v2 instanceof Data_Either.Left) {
                                                                return pure1(Data_Unit.unit);
                                                            };
                                                            throw new Error("Failed pattern match at Prospero.Client (line 205, column 9 - line 207, column 30): " + [ v2.constructor.name ]);
                                                        };
                                                        if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof ServerError) {
                                                            return callback(new Failure(Data_Array_NonEmpty.singleton({
                                                                message: v1.value0.value0
                                                            })));
                                                        };
                                                        return pure1(Data_Unit.unit);
                                                    };
                                                    return bind(liftEffect(Prospero_Client_WebSocket.connect(url)(onOpen)(onMessage)(pure1(Data_Unit.unit))(function (v1) {
                                                        return pure1(Data_Unit.unit);
                                                    })))(function (ws) {
                                                        return discard1(write(ws)(wsRef))(function () {
                                                            return discard1(Effect_Aff_AVar.take(ackVar))(function () {
                                                                return discard1(liftEffect(Prospero_Client_WebSocket.send(ws)(writeJSON2({
                                                                    type: "subscribe",
                                                                    id: "1",
                                                                    payload: {
                                                                        query: query
                                                                    }
                                                                }))))(function () {
                                                                    return pure(function __do() {
                                                                        Prospero_Client_WebSocket.send(ws)(writeJSON3({
                                                                            type: "complete",
                                                                            id: "1"
                                                                        }))();
                                                                        return Prospero_Client_WebSocket.close(ws)();
                                                                    });
                                                                });
                                                            });
                                                        });
                                                    });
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
        };
    };
};
var mutationSelection = function () {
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
var mutationSelection1 = /* #__PURE__ */ mutationSelection()()()()();
var runMutation = function () {
    return function () {
        return function () {
            return function () {
                return function () {
                    return function (dictWriteForeign) {
                        return function (dictReadForeign) {
                            var runMutationSelection1 = runMutationSelection(dictReadForeign)(dictWriteForeign);
                            return function (dictIsSymbol) {
                                var mutationSelection2 = mutationSelection1(dictIsSymbol);
                                return function (url) {
                                    return function (params) {
                                        return runMutationSelection1(url)(params)(mutationSelection2);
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
export {
    injectTypename,
    jsonToGraphQLArgs,
    substituteParams
} from "./foreign.js";
export {
    Success,
    PartialSuccess,
    Failure,
    Selection,
    ConnectionAck,
    Next,
    ServerError,
    ServerComplete,
    mutationSelection,
    normalizeFieldList,
    parseServerMessage,
    recoverPartialSuccess,
    renderArgs,
    renderGql,
    runMutation,
    runMutationSelection,
    runQuery,
    runSelection,
    runSelectionWith,
    selection,
    subscribe,
    subscriptionSelection,
    withArgs,
    recordRowRecord,
    parseGql$34$34NilNil,
    parseGql,
    parseGqlTrimmed$34$34NilNil,
    parseGqlTrimmed,
    parseGqlGo$34$32$34,
    parseGqlGo$34$bslashx0a$34,
    parseGqlGo$34$bslashx09$34,
    parseGqlGo$34$bslashx0d$34,
    parseGqlGo$34$44$34,
    parseGqlGo$34$40$34,
    parseGqlGo$34$123$34,
    parseGqlGo$34$125$34,
    parseGqlGo$34$colon$34,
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
    parseGqlNestedGo$34$bslashx0a$34,
    parseGqlNestedGo$34$bslashx09$34,
    parseGqlNestedGo$34$bslashx0d$34,
    parseGqlNestedGo$34$44$34,
    parseGqlNestedGo$34$40$34,
    parseGqlNestedGo$34$123$34,
    parseGqlNestedGo$34$colon$34,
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
    parseGqlNestedAfterArgs$34$34,
    parseGqlNestedAfterArgs,
    parseGqlNestedContinue$34$34,
    parseGqlNestedContinue,
    parseGqlContinue$34$34,
    parseGqlContinue,
    parseGqlAfterArgs$34$34Cons,
    parseGqlAfterArgs,
    parseGqlAliasedFieldGo$34$32$34,
    parseGqlAliasedFieldGo$34$bslashx2,
    parseGqlAliasedFieldGo$34$bslashx1,
    parseGqlAliasedFieldGo$34$bslashx,
    parseGqlAliasedFieldGo$34$40$34,
    parseGqlAliasedFieldGo$34$123$34,
    parseGqlAliasedFieldGo$34$34C,
    parseGqlAliasedFieldGo,
    parseGqlAliasedAfterSpace4,
    parseGqlAliasedAfterSpace3,
    parseGqlAliasedAfterSpace2,
    parseGqlAliasedAfterSpace1,
    parseGqlAliasedAfterSpace,
    parseGqlAliasedAfterArgs$34,
    parseGqlAliasedAfterArgs,
    parseGqlNestedAliasedFiel9,
    parseGqlNestedAliasedFiel8,
    parseGqlNestedAliasedFiel7,
    parseGqlNestedAliasedFiel6,
    parseGqlNestedAliasedFiel5,
    parseGqlNestedAliasedFiel4,
    parseGqlNestedAliasedFiel3,
    parseGqlNestedAliasedFiel2,
    parseGqlNestedAliasedFiel1,
    parseGqlNestedAliasedFiel,
    parseGqlNestedAliasedAfte7,
    parseGqlNestedAliasedAfte6,
    parseGqlNestedAliasedAfte5,
    parseGqlNestedAliasedAfte4,
    parseGqlNestedAliasedAfte3,
    parseGqlNestedAliasedAfte2,
    parseGqlNestedAliasedAfte1,
    parseGqlNestedAliasedAfte,
    findArgNil,
    findArgCons1,
    findArgCons,
    parseGqlArgs$34$34,
    parseGqlArgs,
    parseGqlArgsStart$34$34,
    parseGqlArgsStart,
    parseGqlArgsGo$34$41$34$34$34,
    parseGqlArgsGo$34$colon$34,
    parseGqlArgsGo$34$32$34,
    parseGqlArgsGo$34$bslashx0a$34,
    parseGqlArgsGo$34$bslashx09$34,
    parseGqlArgsGo$34$bslashx0d$34,
    parseGqlArgsGo,
    parseGqlArgsColon$34$34,
    parseGqlArgsColon,
    parseGqlArgValue$34$34,
    parseGqlArgValue,
    parseGqlArgValueHead$34$dollar$34,
    parseGqlArgValueHead$34$bslash$34$34,
    parseGqlArgValueHead,
    parseGqlParamName$34$34,
    parseGqlParamName,
    parseGqlParamNameGo$34$41$34Con,
    parseGqlParamNameGo$34$44$34,
    parseGqlParamNameGo$34$32$34,
    parseGqlParamNameGo$34$34,
    parseGqlParamNameGo,
    parseGqlArgSep$34$34,
    parseGqlArgSep,
    parseGqlArgSepHead$34$41$34Cons,
    parseGqlArgSepHead$34$44$34,
    parseGqlArgSepHead,
    parseGqlSkipStringBody$34$34,
    parseGqlSkipStringBody,
    parseGqlSkipStringBodyGo$341,
    parseGqlSkipStringBodyGo$34,
    parseGqlSkipStringBodyGo,
    parseGqlLiteralSkip$34$41$34,
    parseGqlLiteralSkip$34$44$34,
    parseGqlLiteralSkip$34$32$34,
    parseGqlLiteralSkip$34$bslashx0a$34,
    parseGqlLiteralSkip$34$bslashx09$34,
    parseGqlLiteralSkip$34$bslashx0d$34,
    parseGqlLiteralSkip$34$34,
    parseGqlLiteralSkip,
    parseGqlLiteralSep$34$34,
    parseGqlLiteralSep,
    parseGqlLiteralSepHead$34$41$34,
    parseGqlLiteralSepHead$34$44$34,
    parseGqlLiteralSepHead,
    findFieldNil,
    findFieldCons1,
    findFieldCons,
    unwrapFieldQuery,
    unwrapFieldMutation,
    unwrapFieldSubscription,
    unwrapFieldOm,
    unwrapFieldArray,
    unwrapFieldMaybe,
    unwrapFieldRecordFunction,
    unwrapField,
    childRecordRecord$34Object$34,
    childRecord,
    scalarResultStringString,
    scalarResultIntInt,
    scalarResultNumberNumber,
    scalarResultBooleanBoolea,
    scalarResultMaybeMaybe,
    scalarResultQuery,
    scalarResultMutation,
    scalarResultSubscription,
    scalarResultOm,
    scalarResultRecordFunctio,
    scalarResult,
    wrapResultQuery,
    wrapResultMutation,
    wrapResultSubscription,
    wrapResultOm,
    wrapResultRecordFunction,
    wrapResultArrayArray,
    wrapResultMaybeMaybe,
    wrapResult,
    extractArgsQueryRecord,
    extractArgsMutationRecord,
    extractArgsQueryUnitRow,
    extractArgsMutationUnitRo,
    extractArgsSubscriptionRo,
    extractArgsRow,
    childKindRecordUnit,
    childKind,
    parseGqlChild,
    unionResultConsNil,
    unionResultConsConsGqlUni,
    parseGqlChildByKindUnion,
    parseGqlChildByKindUnitRe,
    parseGqlChildByKindRecord,
    lowercaseFirst,
    lowercaseChar$34A$34$34a$34,
    lowercaseChar$34B$34$34b$34,
    lowercaseChar$34C$34$34c$34,
    lowercaseChar$34D$34$34d$34,
    lowercaseChar$34E$34$34e$34,
    lowercaseChar$34F$34$34f$34,
    lowercaseChar$34G$34$34g$34,
    lowercaseChar$34H$34$34h$34,
    lowercaseChar$34I$34$34i$34,
    lowercaseChar$34J$34$34j$34,
    lowercaseChar$34K$34$34k$34,
    lowercaseChar$34L$34$34l$34,
    lowercaseChar$34M$34$34m$34,
    lowercaseChar$34N$34$34n$34,
    lowercaseChar$34O$34$34o$34,
    lowercaseChar$34P$34$34p$34,
    lowercaseChar$34Q$34$34q$34,
    lowercaseChar$34R$34$34r$34,
    lowercaseChar$34S$34$34s$34,
    lowercaseChar$34T$34$34t$34,
    lowercaseChar$34U$34$34u$34,
    lowercaseChar$34V$34$34v$34,
    lowercaseChar$34W$34$34w$34,
    lowercaseChar$34X$34$34x$34,
    lowercaseChar$34Y$34$34y$34,
    lowercaseChar$34Z$34$34z$34,
    lowercaseChar,
    findVariantMemberCons1,
    findVariantMemberCons,
    findVariantMemberNil,
    parseGqlUnionNested$34$34,
    parseGqlUnionNested,
    parseGqlUnionNestedGo$34$125$34,
    parseGqlUnionNestedGo$34$32$34,
    parseGqlUnionNestedGo$34$bslashx02,
    parseGqlUnionNestedGo$34$bslashx01,
    parseGqlUnionNestedGo$34$bslashx0,
    parseGqlUnionNestedGo$34$dot$34,
    parseGqlUnionNestedGo,
    parseGqlUnionBrace$34$34,
    parseGqlUnionBrace,
    parseGqlUnionBraceGo$34$123$34,
    parseGqlUnionBraceGo,
    skipDotDotOn$34$34,
    skipDotDotOn,
    skipDotDotOn1$34$dot$34,
    skipDotDotOn1,
    skipDotDotOn2$34$dot$34,
    skipDotDotOn2,
    skipOnKeyword$34$34,
    skipOnKeyword,
    skipOnKeyword1$34o$34,
    skipOnKeyword1,
    skipOnKeyword2$34n$34,
    skipOnKeyword2,
    parseFragmentTypeName$34$34,
    parseFragmentTypeName,
    parseFragmentTypeNameGo$34$32,
    parseFragmentTypeNameGo$34$bslash2,
    parseFragmentTypeNameGo$34$bslash1,
    parseFragmentTypeNameGo$34$bslash,
    parseFragmentTypeNameGo$34$123,
    parseFragmentTypeNameGo$34$34,
    parseFragmentTypeNameGo,
    assertNonEmpty$34$34,
    assertNonEmpty,
    skipSpaces$34$34$34$34,
    skipSpaces,
    skipSpacesGo$34$32$34,
    skipSpacesGo$34$bslashx0a$34,
    skipSpacesGo$34$bslashx09$34,
    skipSpacesGo$34$bslashx0d$34,
    skipSpacesGo
};
export {
    GqlUnion
} from "../Prospero.Client.GqlUnion/index.js";
