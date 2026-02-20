import * as $foreign from "./foreign.js";
import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Apply from "../Control.Apply/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Control_Monad_Free from "../Control.Monad.Free/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Eq from "../Data.Eq/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_String_CodeUnits from "../Data.String.CodeUnits/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Data_Tuple from "../Data.Tuple/index.js";
import * as Data_Unit from "../Data.Unit/index.js";
import * as Tidy_Codegen from "../Tidy.Codegen/index.js";
import * as Tidy_Codegen_Class from "../Tidy.Codegen.Class/index.js";
import * as Tidy_Codegen_Monad from "../Tidy.Codegen.Monad/index.js";
var toQualifiedNameString = /* #__PURE__ */ Tidy_Codegen_Class.toQualifiedNameString();
var binaryOp = /* #__PURE__ */ Tidy_Codegen.binaryOp(/* #__PURE__ */ toQualifiedNameString(Tidy_Codegen_Class.fromTokenQualifiedOperato));
var toQualifiedNameString1 = /* #__PURE__ */ toQualifiedNameString(Tidy_Codegen_Class.fromTokenQualifiedProper);
var typeCtor = /* #__PURE__ */ Tidy_Codegen.typeCtor(toQualifiedNameString1);
var elem = /* #__PURE__ */ Data_Array.elem(Data_Eq.eqString);
var typeRecord = /* #__PURE__ */ Tidy_Codegen.typeRecord(Tidy_Codegen_Class.toNameStringLabel);
var mapFlipped = /* #__PURE__ */ Data_Functor.mapFlipped(Data_Functor.functorArray);
var applySecond = /* #__PURE__ */ Control_Apply.applySecond(/* #__PURE__ */ Tidy_Codegen_Monad.applyCodegenT(Control_Monad_Free.freeMonad));
var pure = /* #__PURE__ */ Control_Applicative.pure(/* #__PURE__ */ Tidy_Codegen_Monad.applicativeCodegenT(Control_Monad_Free.freeMonad));
var typeCtor1 = /* #__PURE__ */ Tidy_Codegen.typeCtor(Tidy_Codegen_Class.toQualifiedNameQualifiedN);
var mapFlipped1 = /* #__PURE__ */ Data_Functor.mapFlipped(Data_Maybe.functorMaybe);
var eqMaybe = /* #__PURE__ */ Data_Maybe.eqMaybe(Data_Eq.eqString);
var elem1 = /* #__PURE__ */ Data_Array.elem(eqMaybe);
var eq = /* #__PURE__ */ Data_Eq.eq(Data_Eq.eqString);
var eq1 = /* #__PURE__ */ Data_Eq.eq(eqMaybe);
var codegenModule = /* #__PURE__ */ Tidy_Codegen_Monad.codegenModule(/* #__PURE__ */ Tidy_Codegen_Class.toNameStringModuleName());
var bindCodegenT = /* #__PURE__ */ Tidy_Codegen_Monad.bindCodegenT(Control_Monad_Free.freeMonad);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit)(bindCodegenT);
var toModuleNameString = /* #__PURE__ */ Tidy_Codegen_Class.toModuleNameString();
var importOpen = /* #__PURE__ */ Tidy_Codegen_Monad.importOpen(Control_Monad_Free.freeMonad)(toModuleNameString);
var bind = /* #__PURE__ */ Control_Bind.bind(bindCodegenT);
var importFrom = /* #__PURE__ */ Tidy_Codegen_Monad.importFrom(Control_Monad_Free.freeMonad)(toModuleNameString)(Tidy_Codegen_Monad.toImportFromImportNameQua);
var toTokenStringQualifiedPro = /* #__PURE__ */ Tidy_Codegen_Class.toTokenStringQualifiedPro();
var importType = /* #__PURE__ */ Tidy_Codegen_Monad.importType(toTokenStringQualifiedPro);
var importClass = /* #__PURE__ */ Tidy_Codegen_Monad.importClass(toTokenStringQualifiedPro);
var importValue = /* #__PURE__ */ Tidy_Codegen_Monad.importValue(/* #__PURE__ */ Tidy_Codegen_Class.toTokenStringQualifiedIde());
var importTypeOp = /* #__PURE__ */ Tidy_Codegen_Monad.importTypeOp(/* #__PURE__ */ Tidy_Codegen_Class.toTokenStringQualifiedSym());
var writeAndExport = /* #__PURE__ */ Tidy_Codegen_Monad.writeAndExport(Control_Monad_Free.freeMonad);
var toNameStringProper = /* #__PURE__ */ Tidy_Codegen_Class.toNameStringProper();
var declNewtype = /* #__PURE__ */ Tidy_Codegen.declNewtype(toNameStringProper)(toNameStringProper);
var write = /* #__PURE__ */ Tidy_Codegen_Monad.write(Control_Monad_Free.freeMonad);
var declDerive = /* #__PURE__ */ Tidy_Codegen.declDerive(toQualifiedNameString1);
var declInstance = /* #__PURE__ */ Tidy_Codegen.declInstance(Tidy_Codegen.declInstanceDeclaration)(toQualifiedNameString1);
var dataCtor = /* #__PURE__ */ Tidy_Codegen.dataCtor(toNameStringProper);
var declData = /* #__PURE__ */ Tidy_Codegen.declData(toNameStringProper);
var instValue = /* #__PURE__ */ Tidy_Codegen.instValue(/* #__PURE__ */ Tidy_Codegen_Class.toNameStringIdent())(Tidy_Codegen_Class.toGuardedExpr);
var binderCtor = /* #__PURE__ */ Tidy_Codegen.binderCtor(toQualifiedNameString1);
var exprIdent = /* #__PURE__ */ Tidy_Codegen.exprIdent(/* #__PURE__ */ toQualifiedNameString(Tidy_Codegen_Class.fromTokenQualifiedIdent));
var typeRow = /* #__PURE__ */ Tidy_Codegen.typeRow(Tidy_Codegen_Class.toNameStringLabel);
var declType = /* #__PURE__ */ Tidy_Codegen.declType(toNameStringProper);
var wrapMetadata = function (meta) {
    return function (baseType) {
        var ops = Data_Array.concat([ (function () {
            if (meta.isDeprecated && meta.deprecationReason instanceof Data_Maybe.Just) {
                return [ binaryOp("#")(Tidy_Codegen.typeApp(typeCtor("Deprecated"))([ Tidy_Codegen.typeString(meta.deprecationReason.value0) ])) ];
            };
            if (meta.isDeprecated && meta.deprecationReason instanceof Data_Maybe.Nothing) {
                return [ binaryOp("#")(Tidy_Codegen.typeApp(typeCtor("Deprecated"))([ Tidy_Codegen.typeString("") ])) ];
            };
            return [  ];
        })(), (function () {
            if (meta.description instanceof Data_Maybe.Just) {
                return [ binaryOp("#")(Tidy_Codegen.typeApp(typeCtor("Described"))([ Tidy_Codegen.typeString(meta.description.value0) ])) ];
            };
            if (meta.description instanceof Data_Maybe.Nothing) {
                return [  ];
            };
            throw new Error("Failed pattern match at Prospero.Codegen (line 172, column 11 - line 174, column 26): " + [ meta.description.constructor.name ]);
        })() ]);
        var v = Data_Array["null"](ops);
        if (v) {
            return baseType;
        };
        if (!v) {
            return Tidy_Codegen.typeOp(baseType)(ops);
        };
        throw new Error("Failed pattern match at Prospero.Codegen (line 176, column 3 - line 178, column 33): " + [ v.constructor.name ]);
    };
};
var wrapInputMetadata = function (iv) {
    return wrapMetadata({
        description: iv.description,
        isDeprecated: false,
        deprecationReason: Data_Maybe.Nothing.value
    });
};
var wrapFieldMetadata = function (f) {
    return wrapMetadata({
        description: f.description,
        isDeprecated: f.isDeprecated,
        deprecationReason: f.deprecationReason
    });
};
var refOfType = function (r) {
    return r.ofType;
};
var refName = function (r) {
    return r.name;
};
var refKind = function (r) {
    return r.kind;
};

// Type reference conversion
var typeRefToType = function (ref) {
    var namedType = function (r) {
        var v = refName(r);
        if (v instanceof Data_Maybe.Just && v.value0 === "String") {
            return typeCtor("String");
        };
        if (v instanceof Data_Maybe.Just && v.value0 === "Int") {
            return typeCtor("Int");
        };
        if (v instanceof Data_Maybe.Just && v.value0 === "Float") {
            return typeCtor("Number");
        };
        if (v instanceof Data_Maybe.Just && v.value0 === "Boolean") {
            return typeCtor("Boolean");
        };
        if (v instanceof Data_Maybe.Just && v.value0 === "ID") {
            return typeCtor("ID");
        };
        if (v instanceof Data_Maybe.Just) {
            return typeCtor(v.value0);
        };
        if (v instanceof Data_Maybe.Nothing) {
            return typeCtor("Unit");
        };
        throw new Error("Failed pattern match at Prospero.Codegen (line 121, column 31 - line 128, column 31): " + [ v.constructor.name ]);
    };
    var nonNullType = function (inner) {
        var v = refKind(inner);
        if (v === "LIST") {
            var v1 = refOfType(inner);
            if (v1 instanceof Data_Maybe.Just) {
                return Tidy_Codegen.typeApp(typeCtor("Array"))([ typeRefToType(v1.value0) ]);
            };
            if (v1 instanceof Data_Maybe.Nothing) {
                return Tidy_Codegen.typeApp(typeCtor("Array"))([ typeCtor("Unit") ]);
            };
            throw new Error("Failed pattern match at Prospero.Codegen (line 116, column 15 - line 118, column 64): " + [ v1.constructor.name ]);
        };
        return namedType(inner);
    };
    var v = refKind(ref);
    if (v === "NON_NULL") {
        var v1 = refOfType(ref);
        if (v1 instanceof Data_Maybe.Just) {
            return nonNullType(v1.value0);
        };
        if (v1 instanceof Data_Maybe.Nothing) {
            return typeCtor("Unit");
        };
        throw new Error("Failed pattern match at Prospero.Codegen (line 107, column 17 - line 109, column 31): " + [ v1.constructor.name ]);
    };
    if (v === "LIST") {
        var v1 = refOfType(ref);
        if (v1 instanceof Data_Maybe.Just) {
            return Tidy_Codegen.typeApp(typeCtor("Maybe"))([ Tidy_Codegen.typeApp(typeCtor("Array"))([ typeRefToType(v1.value0) ]) ]);
        };
        if (v1 instanceof Data_Maybe.Nothing) {
            return Tidy_Codegen.typeApp(typeCtor("Maybe"))([ Tidy_Codegen.typeApp(typeCtor("Array"))([ typeCtor("Unit") ]) ]);
        };
        throw new Error("Failed pattern match at Prospero.Codegen (line 110, column 13 - line 112, column 93): " + [ v1.constructor.name ]);
    };
    return Tidy_Codegen.typeApp(typeCtor("Maybe"))([ namedType(ref) ]);
};
var namedTypeRef = function (r) {
    var v = refName(r);
    if (v instanceof Data_Maybe.Just && v.value0 === "String") {
        return typeCtor("String");
    };
    if (v instanceof Data_Maybe.Just && v.value0 === "Int") {
        return typeCtor("Int");
    };
    if (v instanceof Data_Maybe.Just && v.value0 === "Float") {
        return typeCtor("Number");
    };
    if (v instanceof Data_Maybe.Just && v.value0 === "Boolean") {
        return typeCtor("Boolean");
    };
    if (v instanceof Data_Maybe.Just && v.value0 === "ID") {
        return typeCtor("ID");
    };
    if (v instanceof Data_Maybe.Just) {
        return typeCtor(v.value0);
    };
    if (v instanceof Data_Maybe.Nothing) {
        return typeCtor("Unit");
    };
    throw new Error("Failed pattern match at Prospero.Codegen (line 150, column 32 - line 157, column 29): " + [ v.constructor.name ]);
};
var nonNullTypeRef = function ($copy_ref) {
    var $tco_done = false;
    var $tco_result;
    function $tco_loop(ref) {
        var v = refKind(ref);
        if (v === "NON_NULL") {
            var v1 = refOfType(ref);
            if (v1 instanceof Data_Maybe.Just) {
                $copy_ref = v1.value0;
                return;
            };
            if (v1 instanceof Data_Maybe.Nothing) {
                $tco_done = true;
                return typeCtor("Unit");
            };
            throw new Error("Failed pattern match at Prospero.Codegen (line 141, column 17 - line 143, column 31): " + [ v1.constructor.name ]);
        };
        if (v === "LIST") {
            var v1 = refOfType(ref);
            if (v1 instanceof Data_Maybe.Just) {
                $tco_done = true;
                return Tidy_Codegen.typeApp(typeCtor("Array"))([ typeRefToType(v1.value0) ]);
            };
            if (v1 instanceof Data_Maybe.Nothing) {
                $tco_done = true;
                return Tidy_Codegen.typeApp(typeCtor("Array"))([ typeCtor("Unit") ]);
            };
            throw new Error("Failed pattern match at Prospero.Codegen (line 144, column 13 - line 146, column 62): " + [ v1.constructor.name ]);
        };
        $tco_done = true;
        return namedTypeRef(ref);
    };
    while (!$tco_done) {
        $tco_result = $tco_loop($copy_ref);
    };
    return $tco_result;
};
var inputValueTypeRef = function (iv) {
    return iv.type;
};
var fieldTypeRef = function (f) {
    return f.type;
};

// Name conversions
var capitalize = function (s) {
    var v = Data_String_CodeUnits.uncons(s);
    if (v instanceof Data_Maybe.Just) {
        return Data_String_Common.toUpper(Data_String_CodeUnits.singleton(v.value0.head)) + v.value0.tail;
    };
    if (v instanceof Data_Maybe.Nothing) {
        return s;
    };
    throw new Error("Failed pattern match at Prospero.Codegen (line 99, column 16 - line 101, column 15): " + [ v.constructor.name ]);
};

// Built-in types to skip
var builtinTypes = [ "String", "Int", "Float", "Boolean", "ID", "__Schema", "__Type", "__Field", "__InputValue", "__EnumValue", "__Directive", "__DirectiveLocation", "__TypeKind" ];
var isBuiltin = function (name) {
    return elem(name)(builtinTypes);
};
var argsToType = function (args) {
    var argToField = function (arg) {
        if (arg.defaultValue instanceof Data_Maybe.Just) {
            return new Data_Tuple.Tuple(arg.name, Tidy_Codegen.typeApp(typeCtor("Defaulted"))([ Tidy_Codegen.typeString(arg.defaultValue.value0), nonNullTypeRef(inputValueTypeRef(arg)) ]));
        };
        if (arg.defaultValue instanceof Data_Maybe.Nothing) {
            return new Data_Tuple.Tuple(arg.name, typeRefToType(inputValueTypeRef(arg)));
        };
        throw new Error("Failed pattern match at Prospero.Codegen (line 135, column 34 - line 137, column 70): " + [ arg.defaultValue.constructor.name ]);
    };
    var $121 = Data_Array["null"](args);
    if ($121) {
        return typeCtor("Unit");
    };
    return typeRecord(mapFlipped(args)(argToField))(Data_Maybe.Nothing.value);
};

// Main entry point
var generateModule = function (moduleName) {
    return function (sdl) {
        var traverse_ = function (xs) {
            return function (f) {
                return Data_Array.foldl(function (acc) {
                    return function (x) {
                        return applySecond(acc)(f(x));
                    };
                })(pure(Data_Unit.unit))(xs);
            };
        };
        var rootFields = function (wrapper) {
            return function (hasArgs) {
                return function (t) {
                    var fields = Data_Maybe.fromMaybe([  ])(t.fields);
                    return mapFlipped(fields)(function (f) {
                        var resultType = typeRefToType(fieldTypeRef(f));
                        var wrappedType = (function () {
                            if (hasArgs) {
                                var argType = argsToType(f.args);
                                return Tidy_Codegen.typeApp(typeCtor1(wrapper))([ argType, resultType ]);
                            };
                            return Tidy_Codegen.typeApp(typeCtor1(wrapper))([ resultType ]);
                        })();
                        return new Data_Tuple.Tuple(f.name, wrapFieldMetadata(f)(wrappedType));
                    });
                };
            };
        };
        var schema = $foreign.introspectSDLImpl(sdl);
        var queryName = mapFlipped1(schema.queryType)(function (v) {
            return v.name;
        });
        var mutationName = mapFlipped1(schema.mutationType)(function (v) {
            return v.name;
        });
        var subscriptionName = mapFlipped1(schema.subscriptionType)(function (v) {
            return v.name;
        });
        var isRootType = function (name) {
            return elem1(new Data_Maybe.Just(name))([ queryName, mutationName, subscriptionName ]);
        };
        var userTypes = Data_Array.filter(function (t) {
            if (t.name instanceof Data_Maybe.Just) {
                return !isBuiltin(t.name.value0) && !isRootType(t.name.value0);
            };
            if (t.name instanceof Data_Maybe.Nothing) {
                return false;
            };
            throw new Error("Failed pattern match at Prospero.Codegen (line 189, column 53 - line 191, column 25): " + [ t.name.constructor.name ]);
        })(schema.types);
        var scalars = Data_Array.filter((function () {
            var $137 = eq("SCALAR");
            return function ($138) {
                return $137((function (v) {
                    return v.kind;
                })($138));
            };
        })())(userTypes);
        var enums = Data_Array.filter((function () {
            var $139 = eq("ENUM");
            return function ($140) {
                return $139((function (v) {
                    return v.kind;
                })($140));
            };
        })())(userTypes);
        var objects = Data_Array.filter((function () {
            var $141 = eq("OBJECT");
            return function ($142) {
                return $141((function (v) {
                    return v.kind;
                })($142));
            };
        })())(userTypes);
        var unions = Data_Array.filter((function () {
            var $143 = eq("UNION");
            return function ($144) {
                return $143((function (v) {
                    return v.kind;
                })($144));
            };
        })())(userTypes);
        var inputObjects = Data_Array.filter((function () {
            var $145 = eq("INPUT_OBJECT");
            return function ($146) {
                return $145((function (v) {
                    return v.kind;
                })($146));
            };
        })())(userTypes);
        var interfaces = Data_Array.filter((function () {
            var $147 = eq("INTERFACE");
            return function ($148) {
                return $147((function (v) {
                    return v.kind;
                })($148));
            };
        })())(userTypes);
        var queryType = Data_Array.find(function (t) {
            return eq1(t.name)(queryName);
        })(schema.types);
        var mutationType = Data_Array.find(function (t) {
            return eq1(t.name)(mutationName);
        })(schema.types);
        var subscriptionType = Data_Array.find(function (t) {
            return eq1(t.name)(subscriptionName);
        })(schema.types);
        return Tidy_Codegen.printModule(codegenModule(moduleName)(discard(importOpen("Prelude"))(function () {
            return bind(importFrom("Data.Maybe")(importType("Maybe")))(function () {
                return bind(importFrom("Data.Generic.Rep")(importClass("Generic")))(function () {
                    return bind(importFrom("Data.Newtype")(importClass("Newtype")))(function () {
                        return bind(importFrom("Data.Variant")(importType("Variant")))(function () {
                            return bind(importFrom("Prospero.Metadata")(importClass("IsGql")))(function () {
                                return bind(importFrom("Prospero.Metadata")(importType("Object")))(function () {
                                    return bind(importFrom("Prospero.Metadata")(importType("Enum")))(function () {
                                        return bind(importFrom("Prospero.Metadata")(importType("Union")))(function () {
                                            return bind(importFrom("Prospero.Metadata")(importType("Scalar")))(function () {
                                                return bind(importFrom("Prospero.Metadata")(importType("InputObject")))(function () {
                                                    return bind(importFrom("Prospero.Metadata")(importType("Interface")))(function () {
                                                        return bind(importFrom("Prospero.Scalars")(importType("ID")))(function () {
                                                            return bind(importFrom("Prospero.InputValue")(importClass("FromInputValue")))(function () {
                                                                return bind(importFrom("Prospero.Schema")(importValue("genericFromInputValue")))(function () {
                                                                    return bind(importFrom("Prospero.Schema")(importValue("newtypeFromInputValue")))(function () {
                                                                        return bind(importFrom("Prospero.GqlQuery")(importType("Query")))(function (gqlQuery) {
                                                                            return bind(importFrom("Prospero.GqlQuery")(importType("Mutation")))(function (gqlMutation) {
                                                                                return bind(importFrom("Prospero.GqlQuery")(importType("Subscription")))(function (gqlSubscription) {
                                                                                    return bind(importFrom("Prospero.Metadata")(importType("Described")))(function () {
                                                                                        return bind(importFrom("Prospero.Metadata")(importType("Deprecated")))(function () {
                                                                                            return bind(importFrom("Prospero.Metadata")(importType("Defaulted")))(function () {
                                                                                                return bind(importFrom("Type.Function")(importTypeOp("#")))(function () {
                                                                                                    return discard(traverse_(scalars)(function (t) {
                                                                                                        if (t.name instanceof Data_Maybe.Just) {
                                                                                                            return discard(writeAndExport(declNewtype(t.name.value0)([  ])(t.name.value0)(typeCtor("String"))))(function () {
                                                                                                                return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Newtype")([ typeCtor(t.name.value0), Tidy_Codegen.typeWildcard ])))(function () {
                                                                                                                    return write(declInstance(Data_Maybe.Nothing.value)([  ])("IsGql")([ typeCtor("Scalar"), Tidy_Codegen.typeString(t.name.value0), typeCtor(t.name.value0) ])([  ]));
                                                                                                                });
                                                                                                            });
                                                                                                        };
                                                                                                        if (t.name instanceof Data_Maybe.Nothing) {
                                                                                                            return pure(Data_Unit.unit);
                                                                                                        };
                                                                                                        throw new Error("Failed pattern match at Prospero.Codegen (line 229, column 29 - line 234, column 27): " + [ t.name.constructor.name ]);
                                                                                                    }))(function () {
                                                                                                        return discard(traverse_(enums)(function (t) {
                                                                                                            if (t.name instanceof Data_Maybe.Just) {
                                                                                                                var values = mapFlipped(Data_Maybe.fromMaybe([  ])(t.enumValues))(function (v) {
                                                                                                                    return v.name;
                                                                                                                });
                                                                                                                var ctors = mapFlipped(values)(function (v) {
                                                                                                                    return dataCtor(capitalize(Data_String_Common.toLower(v)))([  ]);
                                                                                                                });
                                                                                                                return discard(writeAndExport(declData(t.name.value0)([  ])(ctors)))(function () {
                                                                                                                    return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Generic")([ typeCtor(t.name.value0), Tidy_Codegen.typeWildcard ])))(function () {
                                                                                                                        return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Eq")([ typeCtor(t.name.value0) ])))(function () {
                                                                                                                            return discard(write(declInstance(Data_Maybe.Nothing.value)([  ])("Show")([ typeCtor(t.name.value0) ])(mapFlipped(values)(function (v) {
                                                                                                                                return instValue("show")([ binderCtor(capitalize(Data_String_Common.toLower(v)))([  ]) ])(Tidy_Codegen.exprString(v));
                                                                                                                            }))))(function () {
                                                                                                                                return discard(write(declInstance(Data_Maybe.Nothing.value)([  ])("FromInputValue")([ typeCtor(t.name.value0) ])([ instValue("fromInputValue")([  ])(exprIdent("genericFromInputValue")) ])))(function () {
                                                                                                                                    return write(declInstance(Data_Maybe.Nothing.value)([  ])("IsGql")([ typeCtor("Enum"), Tidy_Codegen.typeString(t.name.value0), typeCtor(t.name.value0) ])([  ]));
                                                                                                                                });
                                                                                                                            });
                                                                                                                        });
                                                                                                                    });
                                                                                                                });
                                                                                                            };
                                                                                                            if (t.name instanceof Data_Maybe.Nothing) {
                                                                                                                return pure(Data_Unit.unit);
                                                                                                            };
                                                                                                            throw new Error("Failed pattern match at Prospero.Codegen (line 237, column 27 - line 252, column 27): " + [ t.name.constructor.name ]);
                                                                                                        }))(function () {
                                                                                                            return discard(traverse_(objects)(function (t) {
                                                                                                                if (t.name instanceof Data_Maybe.Just) {
                                                                                                                    var fields = Data_Maybe.fromMaybe([  ])(t.fields);
                                                                                                                    var recFields = mapFlipped(fields)(function (f) {
                                                                                                                        return new Data_Tuple.Tuple(f.name, wrapFieldMetadata(f)(typeRefToType(fieldTypeRef(f))));
                                                                                                                    });
                                                                                                                    return discard(writeAndExport(declNewtype(t.name.value0)([  ])(t.name.value0)(typeRecord(recFields)(Data_Maybe.Nothing.value))))(function () {
                                                                                                                        return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Newtype")([ typeCtor(t.name.value0), Tidy_Codegen.typeWildcard ])))(function () {
                                                                                                                            return write(declInstance(Data_Maybe.Nothing.value)([  ])("IsGql")([ typeCtor("Object"), Tidy_Codegen.typeString(t.name.value0), typeCtor(t.name.value0) ])([  ]));
                                                                                                                        });
                                                                                                                    });
                                                                                                                };
                                                                                                                if (t.name instanceof Data_Maybe.Nothing) {
                                                                                                                    return pure(Data_Unit.unit);
                                                                                                                };
                                                                                                                throw new Error("Failed pattern match at Prospero.Codegen (line 255, column 29 - line 262, column 27): " + [ t.name.constructor.name ]);
                                                                                                            }))(function () {
                                                                                                                return discard(traverse_(inputObjects)(function (t) {
                                                                                                                    if (t.name instanceof Data_Maybe.Just) {
                                                                                                                        var fields = Data_Maybe.fromMaybe([  ])(t.inputFields);
                                                                                                                        var recFields = mapFlipped(fields)(function (f) {
                                                                                                                            return new Data_Tuple.Tuple(f.name, wrapInputMetadata(f)(typeRefToType(inputValueTypeRef(f))));
                                                                                                                        });
                                                                                                                        return discard(writeAndExport(declNewtype(t.name.value0)([  ])(t.name.value0)(typeRecord(recFields)(Data_Maybe.Nothing.value))))(function () {
                                                                                                                            return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Newtype")([ typeCtor(t.name.value0), Tidy_Codegen.typeWildcard ])))(function () {
                                                                                                                                return discard(write(declInstance(Data_Maybe.Nothing.value)([  ])("IsGql")([ typeCtor("InputObject"), Tidy_Codegen.typeString(t.name.value0), typeCtor(t.name.value0) ])([  ])))(function () {
                                                                                                                                    return write(declInstance(Data_Maybe.Nothing.value)([  ])("FromInputValue")([ typeCtor(t.name.value0) ])([ instValue("fromInputValue")([  ])(exprIdent("newtypeFromInputValue")) ]));
                                                                                                                                });
                                                                                                                            });
                                                                                                                        });
                                                                                                                    };
                                                                                                                    if (t.name instanceof Data_Maybe.Nothing) {
                                                                                                                        return pure(Data_Unit.unit);
                                                                                                                    };
                                                                                                                    throw new Error("Failed pattern match at Prospero.Codegen (line 265, column 34 - line 274, column 27): " + [ t.name.constructor.name ]);
                                                                                                                }))(function () {
                                                                                                                    return discard(traverse_(interfaces)(function (t) {
                                                                                                                        if (t.name instanceof Data_Maybe.Just) {
                                                                                                                            var fields = Data_Maybe.fromMaybe([  ])(t.fields);
                                                                                                                            var recFields = mapFlipped(fields)(function (f) {
                                                                                                                                return new Data_Tuple.Tuple(f.name, wrapFieldMetadata(f)(typeRefToType(fieldTypeRef(f))));
                                                                                                                            });
                                                                                                                            return discard(writeAndExport(declNewtype(t.name.value0)([  ])(t.name.value0)(typeRecord(recFields)(Data_Maybe.Nothing.value))))(function () {
                                                                                                                                return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Newtype")([ typeCtor(t.name.value0), Tidy_Codegen.typeWildcard ])))(function () {
                                                                                                                                    return write(declInstance(Data_Maybe.Nothing.value)([  ])("IsGql")([ typeCtor("Interface"), Tidy_Codegen.typeString(t.name.value0), typeCtor(t.name.value0) ])([  ]));
                                                                                                                                });
                                                                                                                            });
                                                                                                                        };
                                                                                                                        if (t.name instanceof Data_Maybe.Nothing) {
                                                                                                                            return pure(Data_Unit.unit);
                                                                                                                        };
                                                                                                                        throw new Error("Failed pattern match at Prospero.Codegen (line 277, column 32 - line 284, column 27): " + [ t.name.constructor.name ]);
                                                                                                                    }))(function () {
                                                                                                                        return discard(traverse_(unions)(function (t) {
                                                                                                                            if (t.name instanceof Data_Maybe.Just) {
                                                                                                                                var members = mapFlipped(Data_Maybe.fromMaybe([  ])(t.possibleTypes))(function (v) {
                                                                                                                                    return v.name;
                                                                                                                                });
                                                                                                                                var variantRow = typeRow(mapFlipped(members)(function (m) {
                                                                                                                                    return new Data_Tuple.Tuple(m, typeCtor(m));
                                                                                                                                }))(Data_Maybe.Nothing.value);
                                                                                                                                return discard(writeAndExport(declNewtype(t.name.value0)([  ])(t.name.value0)(Tidy_Codegen.typeApp(typeCtor("Variant"))([ variantRow ]))))(function () {
                                                                                                                                    return discard(write(declDerive(Data_Maybe.Nothing.value)([  ])("Newtype")([ typeCtor(t.name.value0), Tidy_Codegen.typeWildcard ])))(function () {
                                                                                                                                        return write(declInstance(Data_Maybe.Nothing.value)([  ])("IsGql")([ typeCtor("Union"), Tidy_Codegen.typeString(t.name.value0), typeCtor(t.name.value0) ])([  ]));
                                                                                                                                    });
                                                                                                                                });
                                                                                                                            };
                                                                                                                            if (t.name instanceof Data_Maybe.Nothing) {
                                                                                                                                return pure(Data_Unit.unit);
                                                                                                                            };
                                                                                                                            throw new Error("Failed pattern match at Prospero.Codegen (line 287, column 28 - line 294, column 27): " + [ t.name.constructor.name ]);
                                                                                                                        }))(function () {
                                                                                                                            var schemaFields = Data_Array.concat([ Data_Maybe.maybe([  ])(rootFields(gqlQuery)(true))(queryType), Data_Maybe.maybe([  ])(rootFields(gqlMutation)(true))(mutationType), Data_Maybe.maybe([  ])(rootFields(gqlSubscription)(false))(subscriptionType) ]);
                                                                                                                            return writeAndExport(declType("Schema")([  ])(typeRecord(schemaFields)(Data_Maybe.Nothing.value)));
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
        })));
    };
};
export {
    generateModule
};
