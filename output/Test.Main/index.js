import * as Control_Applicative from "../Control.Applicative/index.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Either from "../Data.Either/index.js";
import * as Data_Eq from "../Data.Eq/index.js";
import * as Data_Foldable from "../Data.Foldable/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_Generic_Rep from "../Data.Generic.Rep/index.js";
import * as Data_Identity from "../Data.Identity/index.js";
import * as Data_Map_Internal from "../Data.Map.Internal/index.js";
import * as Data_Maybe from "../Data.Maybe/index.js";
import * as Data_Ord from "../Data.Ord/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Data_String_CodePoints from "../Data.String.CodePoints/index.js";
import * as Data_String_Common from "../Data.String.Common/index.js";
import * as Data_Tuple from "../Data.Tuple/index.js";
import * as Data_Unit from "../Data.Unit/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Effect_Exception from "../Effect.Exception/index.js";
import * as Prospero_Execution from "../Prospero.Execution/index.js";
import * as Prospero_GraphQLError from "../Prospero.GraphQLError/index.js";
import * as Prospero_Http from "../Prospero.Http/index.js";
import * as Prospero_InputValue from "../Prospero.InputValue/index.js";
import * as Prospero_Parser from "../Prospero.Parser/index.js";
import * as Prospero_Parser_AST from "../Prospero.Parser.AST/index.js";
import * as Prospero_ResponseValue from "../Prospero.ResponseValue/index.js";
import * as Prospero_RootResolver from "../Prospero.RootResolver/index.js";
import * as Prospero_SDL from "../Prospero.SDL/index.js";
import * as Prospero_Scalars from "../Prospero.Scalars/index.js";
import * as Prospero_Schema from "../Prospero.Schema/index.js";
import * as Prospero_SchemaTransform from "../Prospero.SchemaTransform/index.js";
import * as Prospero_Types from "../Prospero.Types/index.js";
import * as Prospero_Validation from "../Prospero.Validation/index.js";
import * as Prospero_Wrapper from "../Prospero.Wrapper/index.js";
import * as Test_Spec from "../Test.Spec/index.js";
import * as Test_Spec_Assertions from "../Test.Spec.Assertions/index.js";
import * as Test_Spec_Reporter_Console from "../Test.Spec.Reporter.Console/index.js";
import * as Test_Spec_Runner from "../Test.Spec.Runner/index.js";
import * as Yoga_Om from "../Yoga.Om/index.js";
var NewHopeIsSymbol = {
    reflectSymbol: function () {
        return "NewHope";
    }
};
var EmpireIsSymbol = {
    reflectSymbol: function () {
        return "Empire";
    }
};
var JediIsSymbol = {
    reflectSymbol: function () {
        return "Jedi";
    }
};
var gqlEnumResolveSum = /* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(NewHopeIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveSum(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(EmpireIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumResolveConstructor(JediIsSymbol)));
var nameIsSymbol = {
    reflectSymbol: function () {
        return "name";
    }
};
var gqlSchemaGqlNameRecordGql = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlNameRecordGql({
    reflectSymbol: function () {
        return "Character";
    }
})()(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "age";
    }
})(Prospero_Schema.gqlSchemaIntGqlNonNullGql)()(Prospero_Schema.gqlFieldArgs)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons(nameIsSymbol)(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()());
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var gqlSchemaRecordGqlNonNull = /* #__PURE__ */ Prospero_Schema.gqlSchemaRecordGqlNonNull();
var gqlSchemaFieldsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "id";
    }
});
var gqlSchemaGqlInterfaceReco = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlInterfaceReco({
    reflectSymbol: function () {
        return "Node";
    }
})()(/* #__PURE__ */ gqlSchemaFieldsCons(Prospero_Schema.gqlSchemaIDGqlNonNullGqlI)()(Prospero_Schema.gqlFieldArgs)(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "label";
    }
})(Prospero_Schema.gqlSchemaStringGqlNonNull)()(Prospero_Schema.gqlFieldArgs)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()());
var pure = /* #__PURE__ */ Control_Applicative.pure(Yoga_Om.applicativeOm);
var gqlSchemaOm = /* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaIDGqlNonNullGqlI);
var lookup = /* #__PURE__ */ Data_Map_Internal.lookup(Data_Ord.ordString);
var gqlSchemaArgsCons = /* #__PURE__ */ Prospero_Schema.gqlSchemaArgsCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_Schema.gqlSchemaStringGqlNonNull)(Prospero_Schema.gqlSchemaArgsNil);
var gqlSchemaRecordGqlNonNull1 = /* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "character";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaRecordFunction()(/* #__PURE__ */ Prospero_InputValue.fromInputRecordCons(nameIsSymbol)(Prospero_InputValue.fromInputValueString)(Prospero_InputValue.fromInputRecordNilRow)()())(gqlSchemaArgsCons)(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaMaybeGqlNullable(gqlSchemaGqlNameRecordGql)()))())()(/* #__PURE__ */ Prospero_Schema.gqlFieldArgsRecordFunctio()(gqlSchemaArgsCons))(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "characters";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaArrayGqlNonNullG(gqlSchemaGqlNameRecordGql)))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()())()()());
var describe = /* #__PURE__ */ Test_Spec.describe(Data_Identity.monadIdentity);
var discard = /* #__PURE__ */ Control_Bind.discard(Control_Bind.discardUnit);
var discard1 = /* #__PURE__ */ discard(/* #__PURE__ */ Test_Spec.bindSpecT(Data_Identity.bindIdentity));
var it = /* #__PURE__ */ Test_Spec.it(Data_Identity.monadIdentity)(Test_Spec.exampleMUnit);
var bind = /* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff);
var shouldEqual = /* #__PURE__ */ Test_Spec_Assertions.shouldEqual(Effect_Aff.monadThrowAff);
var shouldEqual1 = /* #__PURE__ */ shouldEqual(Prospero_ResponseValue.showResponseValue)(Prospero_ResponseValue.eqResponseValue);
var fromFoldable = /* #__PURE__ */ Data_Map_Internal.fromFoldable(Data_Ord.ordString)(Data_Foldable.foldableArray);
var shouldEqual2 = /* #__PURE__ */ shouldEqual(Data_Show.showString)(Data_Eq.eqString);
var showEither = /* #__PURE__ */ Data_Either.showEither(Data_Show.showString);
var showArray = /* #__PURE__ */ Data_Show.showArray(Prospero_Execution.showSelection);
var eqEither = /* #__PURE__ */ Data_Either.eqEither(Data_Eq.eqString);
var eqArray = /* #__PURE__ */ Data_Eq.eqArray(Prospero_Execution.eqSelection);
var shouldEqual3 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ showEither(showArray))(/* #__PURE__ */ eqEither(eqArray));
var fail = /* #__PURE__ */ Test_Spec_Assertions.fail(Effect_Aff.monadThrowAff);
var showRecord = /* #__PURE__ */ Data_Show.showRecord()();
var operationTypeIsSymbol = {
    reflectSymbol: function () {
        return "operationType";
    }
};
var selectionsIsSymbol = {
    reflectSymbol: function () {
        return "selections";
    }
};
var eqRec = /* #__PURE__ */ Data_Eq.eqRec();
var eqRowCons = /* #__PURE__ */ Data_Eq.eqRowCons(Data_Eq.eqRowNil)();
var shouldEqual4 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ showEither(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(operationTypeIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(selectionsIsSymbol)(showArray))(Prospero_Parser_AST.showOperationType))))(/* #__PURE__ */ eqEither(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(selectionsIsSymbol)(eqArray))()(operationTypeIsSymbol)(Prospero_Parser_AST.eqOperationType))));
var shouldEqual5 = /* #__PURE__ */ shouldEqual(Prospero_Parser_AST.showOperationType)(Prospero_Parser_AST.eqOperationType);
var mkSchemaWithMutations = /* #__PURE__ */ Prospero_RootResolver.mkSchemaWithMutations(gqlSchemaRecordGqlNonNull1)(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "greet";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(Prospero_Schema.gqlSchemaStringGqlNonNull))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()));
var discard2 = /* #__PURE__ */ discard(Effect_Aff.bindAff);
var shouldEqual6 = /* #__PURE__ */ shouldEqual(Data_Show.showBoolean)(Data_Eq.eqBoolean);
var elem = /* #__PURE__ */ Data_Array.elem(Data_Eq.eqString);
var mkSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ gqlSchemaFieldsCons(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()));
var fromInputValue = /* #__PURE__ */ Prospero_InputValue.fromInputValue(Prospero_Scalars.fromInputValueID);
var shouldEqual7 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(Prospero_Scalars.showID))(/* #__PURE__ */ Data_Maybe.eqMaybe(Prospero_Scalars.eqID));
var resolve = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchemaGqlInterfaceReco);
var showArray1 = /* #__PURE__ */ Data_Show.showArray(Prospero_GraphQLError.showPathSegment);
var eqArray1 = /* #__PURE__ */ Data_Eq.eqArray(Prospero_GraphQLError.eqPathSegment);
var shouldEqual8 = /* #__PURE__ */ shouldEqual(showArray1)(eqArray1);
var columnIsSymbol = {
    reflectSymbol: function () {
        return "column";
    }
};
var lineIsSymbol = {
    reflectSymbol: function () {
        return "line";
    }
};
var showArray2 = /* #__PURE__ */ Data_Show.showArray(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(columnIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(lineIsSymbol)(Data_Show.showInt))(Data_Show.showInt)));
var eqArray2 = /* #__PURE__ */ Data_Eq.eqArray(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(lineIsSymbol)(Data_Eq.eqInt))()(columnIsSymbol)(Data_Eq.eqInt)));
var shouldEqual9 = /* #__PURE__ */ shouldEqual(showArray2)(eqArray2);
var extensionsIsSymbol = {
    reflectSymbol: function () {
        return "extensions";
    }
};
var locationsIsSymbol = {
    reflectSymbol: function () {
        return "locations";
    }
};
var messageIsSymbol = {
    reflectSymbol: function () {
        return "message";
    }
};
var pathIsSymbol = {
    reflectSymbol: function () {
        return "path";
    }
};
var showMap = /* #__PURE__ */ Data_Map_Internal.showMap(Data_Show.showString);
var eqMap = /* #__PURE__ */ Data_Map_Internal.eqMap(Data_Eq.eqString);
var shouldEqual10 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Show.showArray(/* #__PURE__ */ showRecord(/* #__PURE__ */ Data_Show.showRecordFieldsCons(extensionsIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsCons(locationsIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsCons(messageIsSymbol)(/* #__PURE__ */ Data_Show.showRecordFieldsConsNil(pathIsSymbol)(showArray1))(Data_Show.showString))(showArray2))(/* #__PURE__ */ showMap(Prospero_ResponseValue.showResponseValue)))))(/* #__PURE__ */ Data_Eq.eqArray(/* #__PURE__ */ eqRec(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ Data_Eq.eqRowCons(/* #__PURE__ */ eqRowCons(pathIsSymbol)(eqArray1))()(messageIsSymbol)(Data_Eq.eqString))()(locationsIsSymbol)(eqArray2))()(extensionsIsSymbol)(/* #__PURE__ */ eqMap(Prospero_ResponseValue.eqResponseValue)))));
var shouldEqual11 = /* #__PURE__ */ shouldEqual(Data_Show.showInt)(Data_Eq.eqInt);
var map = /* #__PURE__ */ Data_Functor.map(Data_Functor.functorArray);
var shouldEqual12 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(Data_Show.showString))(/* #__PURE__ */ Data_Maybe.eqMaybe(Data_Eq.eqString));
var shouldEqual13 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(/* #__PURE__ */ showMap(Prospero_InputValue.showInputValue)))(/* #__PURE__ */ Data_Maybe.eqMaybe(/* #__PURE__ */ eqMap(Prospero_InputValue.eqInputValue)));
var pure1 = /* #__PURE__ */ Control_Applicative.pure(Effect_Aff.applicativeAff);
var NewHope = /* #__PURE__ */ (function () {
    function NewHope() {

    };
    NewHope.value = new NewHope();
    return NewHope;
})();
var Empire = /* #__PURE__ */ (function () {
    function Empire() {

    };
    Empire.value = new Empire();
    return Empire;
})();
var Jedi = /* #__PURE__ */ (function () {
    function Jedi() {

    };
    Jedi.value = new Jedi();
    return Jedi;
})();
var AsHuman = /* #__PURE__ */ (function () {
    function AsHuman(value0) {
        this.value0 = value0;
    };
    AsHuman.create = function (value0) {
        return new AsHuman(value0);
    };
    return AsHuman;
})();
var AsDroid = /* #__PURE__ */ (function () {
    function AsDroid(value0) {
        this.value0 = value0;
    };
    AsDroid.create = function (value0) {
        return new AsDroid(value0);
    };
    return AsDroid;
})();
var showEpisode = {
    show: function (v) {
        if (v instanceof NewHope) {
            return "NewHope";
        };
        if (v instanceof Empire) {
            return "Empire";
        };
        if (v instanceof Jedi) {
            return "Jedi";
        };
        throw new Error("Failed pattern match at Test.Main (line 55, column 1 - line 58, column 21): " + [ v.constructor.name ]);
    }
};
var genericSearchResult_ = {
    to: function (x) {
        if (x instanceof Data_Generic_Rep.Inl) {
            return new AsHuman(x.value0);
        };
        if (x instanceof Data_Generic_Rep.Inr) {
            return new AsDroid(x.value0);
        };
        throw new Error("Failed pattern match at Test.Main (line 67, column 1 - line 67, column 39): " + [ x.constructor.name ]);
    },
    from: function (x) {
        if (x instanceof AsHuman) {
            return new Data_Generic_Rep.Inl(x.value0);
        };
        if (x instanceof AsDroid) {
            return new Data_Generic_Rep.Inr(x.value0);
        };
        throw new Error("Failed pattern match at Test.Main (line 67, column 1 - line 67, column 39): " + [ x.constructor.name ]);
    }
};
var gqlSchemaGqlUnionGqlNonNu = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlUnionGqlNonNu({
    reflectSymbol: function () {
        return "SearchResult";
    }
})(genericSearchResult_)(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersSum(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersConstructo({
    reflectSymbol: function () {
        return "AsHuman";
    }
})(gqlSchemaGqlNameRecordGql))(/* #__PURE__ */ Prospero_Schema.gqlUnionMembersConstructo({
    reflectSymbol: function () {
        return "AsDroid";
    }
})(gqlSchemaGqlNameRecordGql)));
var resolve1 = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchemaGqlUnionGqlNonNu);
var genericEpisode_ = {
    to: function (x) {
        if (x instanceof Data_Generic_Rep.Inl) {
            return NewHope.value;
        };
        if (x instanceof Data_Generic_Rep.Inr && x.value0 instanceof Data_Generic_Rep.Inl) {
            return Empire.value;
        };
        if (x instanceof Data_Generic_Rep.Inr && x.value0 instanceof Data_Generic_Rep.Inr) {
            return Jedi.value;
        };
        throw new Error("Failed pattern match at Test.Main (line 52, column 1 - line 52, column 34): " + [ x.constructor.name ]);
    },
    from: function (x) {
        if (x instanceof NewHope) {
            return new Data_Generic_Rep.Inl(Data_Generic_Rep.NoArguments.value);
        };
        if (x instanceof Empire) {
            return new Data_Generic_Rep.Inr(new Data_Generic_Rep.Inl(Data_Generic_Rep.NoArguments.value));
        };
        if (x instanceof Jedi) {
            return new Data_Generic_Rep.Inr(new Data_Generic_Rep.Inr(Data_Generic_Rep.NoArguments.value));
        };
        throw new Error("Failed pattern match at Test.Main (line 52, column 1 - line 52, column 34): " + [ x.constructor.name ]);
    }
};
var gqlSchemaGqlEnumGqlNonNul = /* #__PURE__ */ Prospero_Schema.gqlSchemaGqlEnumGqlNonNul({
    reflectSymbol: function () {
        return "Episode";
    }
})(genericEpisode_)(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(NewHopeIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesSum(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(EmpireIsSymbol))(/* #__PURE__ */ Prospero_Schema.gqlEnumValuesConstructorN(JediIsSymbol))))(gqlEnumResolveSum);
var resolve2 = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchemaGqlEnumGqlNonNul);
var fromInputValueEpisode = {
    fromInputValue: /* #__PURE__ */ Prospero_Schema.genericFromInputValue(genericEpisode_)(gqlEnumResolveSum)
};
var fromInputValue1 = /* #__PURE__ */ Prospero_InputValue.fromInputValue(fromInputValueEpisode);
var eqEpisode = {
    eq: function (x) {
        return function (y) {
            if (x instanceof NewHope && y instanceof NewHope) {
                return true;
            };
            if (x instanceof Empire && y instanceof Empire) {
                return true;
            };
            if (x instanceof Jedi && y instanceof Jedi) {
                return true;
            };
            return false;
        };
    }
};
var shouldEqual14 = /* #__PURE__ */ shouldEqual(/* #__PURE__ */ Data_Maybe.showMaybe(showEpisode))(/* #__PURE__ */ Data_Maybe.eqMaybe(eqEpisode));
var testResolve = /* #__PURE__ */ Prospero_Schema.resolve(gqlSchemaGqlNameRecordGql);
var runTestOm = /* #__PURE__ */ Yoga_Om.runOm()()()({})({
    exception: function (err) {
        return liftEffect(Effect_Exception.throwException(err));
    }
});
var nodeSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "node";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(gqlSchemaGqlInterfaceReco))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    node: /* #__PURE__ */ pure({
        id: "1",
        label: "x"
    })
});
var idSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "userId";
    }
})(gqlSchemaOm)()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    userId: /* #__PURE__ */ pure("x")
});
var extractTypeNames = /* #__PURE__ */ (function () {
    var extractName = function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = lookup("name")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.StringValue) {
                return new Data_Maybe.Just(v1.value0.value0);
            };
            return Data_Maybe.Nothing.value;
        };
        return Data_Maybe.Nothing.value;
    };
    return function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = lookup("__schema")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                var v2 = lookup("types")(v1.value0.value0);
                if (v2 instanceof Data_Maybe.Just && v2.value0 instanceof Prospero_ResponseValue.ListValue) {
                    return Data_Array.mapMaybe(extractName)(v2.value0.value0);
                };
                return [  ];
            };
            return [  ];
        };
        return [  ];
    };
})();
var extractDirectiveNames = /* #__PURE__ */ (function () {
    var extractName = function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = lookup("name")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.StringValue) {
                return new Data_Maybe.Just(v1.value0.value0);
            };
            return Data_Maybe.Nothing.value;
        };
        return Data_Maybe.Nothing.value;
    };
    return function (v) {
        if (v instanceof Prospero_ResponseValue.ObjectValue) {
            var v1 = lookup("__schema")(v.value0);
            if (v1 instanceof Data_Maybe.Just && v1.value0 instanceof Prospero_ResponseValue.ObjectValue) {
                var v2 = lookup("directives")(v1.value0.value0);
                if (v2 instanceof Data_Maybe.Just && v2.value0 instanceof Prospero_ResponseValue.ListValue) {
                    return Data_Array.mapMaybe(extractName)(v2.value0.value0);
                };
                return [  ];
            };
            return [  ];
        };
        return [  ];
    };
})();
var expectedSDL = /* #__PURE__ */ Data_String_Common.joinWith("\x0a\x0a")([ /* #__PURE__ */ Data_String_Common.joinWith("\x0a")([ "type Object {", "  character(name: String!): Character", "  characters: [Character!]!", "}" ]), /* #__PURE__ */ Data_String_Common.joinWith("\x0a")([ "type Character {", "  age: Int!", "  name: String!", "}" ]) ]);
var enumSchema = /* #__PURE__ */ (function () {
    return Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull(Prospero_Schema.gqlSchemaFieldsCons({
        reflectSymbol: function () {
            return "episode";
        }
    })(Prospero_Schema.gqlSchemaOm(gqlSchemaGqlEnumGqlNonNul))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
        episode: pure(Empire.value)
    });
})();
var dummyType = /* #__PURE__ */ (function () {
    return new Prospero_Types.NamedType({
        kind: Prospero_Types["Object"].value,
        name: "Query",
        description: Data_Maybe.Nothing.value,
        fields: [  ],
        enumValues: [  ],
        possibleTypes: [  ]
    });
})();
var dateSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(/* #__PURE__ */ gqlSchemaRecordGqlNonNull(/* #__PURE__ */ Prospero_Schema.gqlSchemaFieldsCons({
    reflectSymbol: function () {
        return "date";
    }
})(/* #__PURE__ */ Prospero_Schema.gqlSchemaOm(/* #__PURE__ */ Prospero_Schema.gqlSchemaGqlCustomScalarS({
    reflectSymbol: function () {
        return "DateTime";
    }
})))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
    date: /* #__PURE__ */ pure("2024-01-01")
});
var contains = function (needle) {
    return function (haystack) {
        return Data_Maybe.isJust(Data_String_CodePoints.indexOf(needle)(haystack));
    };
};
var bob = {
    name: "Bob",
    age: 25
};
var unionSchema = /* #__PURE__ */ (function () {
    return Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull(Prospero_Schema.gqlSchemaFieldsCons({
        reflectSymbol: function () {
            return "search";
        }
    })(Prospero_Schema.gqlSchemaOm(gqlSchemaGqlUnionGqlNonNu))()(Prospero_Schema.gqlFieldArgsOm)(Prospero_Schema.gqlSchemaFieldsNilRow)()()()))({
        search: pure(new AsDroid(bob))
    });
})();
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
    }
};
var testSchema = /* #__PURE__ */ Prospero_RootResolver.mkSchema(gqlSchemaRecordGqlNonNull1)(queries);
var main = /* #__PURE__ */ Effect_Aff.launchAff_(/* #__PURE__ */ Test_Spec_Runner.runSpec()([ Test_Spec_Reporter_Console.consoleReporter ])(/* #__PURE__ */ describe("Prospero")(/* #__PURE__ */ discard1(/* #__PURE__ */ describe("Schema resolution")(/* #__PURE__ */ discard1(/* #__PURE__ */ it("resolves scalar fields")(/* #__PURE__ */ (function () {
    var step = testResolve(alice);
    return bind(runTestOm(Prospero_Execution.executeStep([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ])(step)))(function (result) {
        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_ResponseValue.IntValue(30)), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])));
    });
})()))(function () {
    return discard1(it("resolves array fields")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("characters", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])), new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Bob")) ])) ])) ])));
    })))(function () {
        return discard1(it("resolves fields with arguments")((function () {
            var args = fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]);
            return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("character")(args)([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ])))(function (result) {
                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("character", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_ResponseValue.IntValue(30)), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ]))) ])));
            });
        })()))(function () {
            return it("resolves missing field arguments to null")((function () {
                var args = fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Nobody")) ]);
                return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("character")(args)([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                    return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("character", Prospero_ResponseValue.NullValue.value) ])));
                });
            })());
        });
    });
})))(function () {
    return discard1(describe("SDL generation")(it("renders the schema as GraphQL SDL")((function () {
        var sdl = Prospero_SDL.toSDL(testSchema);
        return shouldEqual2(sdl)(expectedSDL);
    })())))(function () {
        return discard1(describe("Query parsing")(discard1(it("parses simple fields")(shouldEqual3(Prospero_Parser.parseQuery("{ name age }"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]))))(function () {
            return discard1(it("parses nested selections")(shouldEqual3(Prospero_Parser.parseQuery("{ characters { name } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                return discard1(it("parses fields with arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ character(name: \"Alice\") { name age } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                    return discard1(it("parses named queries")(shouldEqual3(Prospero_Parser.parseQuery("query GetCharacters { characters { name } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                        return discard1(it("parses integer arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ user(age: 30) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("user")(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_InputValue.InputInt(30)) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                            return discard1(it("parses boolean arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ users(active: true) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("users")(fromFoldable([ new Data_Tuple.Tuple("active", new Prospero_InputValue.InputBoolean(true)) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                return discard1(it("parses null arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ user(name: null) { age } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("user")(fromFoldable([ new Data_Tuple.Tuple("name", Prospero_InputValue.InputNull.value) ]))([ Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                                    return discard1(it("parses mutation operations")(shouldEqual3(Prospero_Parser.parseQuery("mutation CreateUser { createUser { name } }"))(new Data_Either.Right([ Prospero_Execution.field("createUser")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                        return discard1(it("parses subscription operations")(shouldEqual3(Prospero_Parser.parseQuery("subscription OnMessage { newMessage { text } }"))(new Data_Either.Right([ Prospero_Execution.field("newMessage")([ Prospero_Execution.field("text")([  ]) ]) ]))))(function () {
                                            return discard1(it("parses variable definitions")(shouldEqual3(Prospero_Parser.parseQuery("query GetChar($name: String!) { character(name: \"x\") { age } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("x")) ]))([ Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                                                return discard1(it("applies @skip directive")(shouldEqual3(Prospero_Parser.parseQuery("{ name @skip(if: true) age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ]))))(function () {
                                                    return discard1(it("parses block strings")(shouldEqual3(Prospero_Parser.parseQuery("{ field(desc: \"\"\"hello world\"\"\") { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("field")(fromFoldable([ new Data_Tuple.Tuple("desc", new Prospero_InputValue.InputString("hello world")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                                        return discard1(it("parses enum values")(shouldEqual3(Prospero_Parser.parseQuery("{ hero(episode: EMPIRE) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("hero")(fromFoldable([ new Data_Tuple.Tuple("episode", new Prospero_InputValue.InputEnum("EMPIRE")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                                            return discard1(it("parses multiple arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ user(name: \"Alice\", age: 30) { name } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("user")(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_InputValue.InputInt(30)), new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                                                                return it("parses comments")(shouldEqual3(Prospero_Parser.parseQuery("{ # this is a comment\x0a  name\x0a  age\x0a}"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ])));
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
        })))(function () {
            return discard1(describe("Aliases")(discard1(it("parses alias on field")(shouldEqual3(Prospero_Parser.parseQuery("{ n: name }"))(new Data_Either.Right([ new Prospero_Execution.Field({
                responseKey: "n",
                fieldName: "name"
            }, [  ]) ]))))(function () {
                return discard1(it("parses alias on field with arguments")(shouldEqual3(Prospero_Parser.parseQuery("{ a: character(name: \"Alice\") { name } }"))(new Data_Either.Right([ new Prospero_Execution.FieldWithArgs({
                    responseKey: "a",
                    fieldName: "character"
                }, fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]), [ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                    return it("executes alias with correct response key")((function () {
                        var v = Prospero_Parser.parseQuery("{ a: character(name: \"Alice\") { name } }");
                        if (v instanceof Data_Either.Left) {
                            return fail(v.value0);
                        };
                        if (v instanceof Data_Either.Right) {
                            return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("a", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ]))) ])));
                            });
                        };
                        throw new Error("Failed pattern match at Test.Main (line 265, column 9 - line 274, column 16): " + [ v.constructor.name ]);
                    })());
                });
            })))(function () {
                return discard1(describe("Fragments")(discard1(it("inlines fragment spread")(shouldEqual3(Prospero_Parser.parseQuery("fragment CharFields on Character { name age } query { character(name: \"Alice\") { ...CharFields } }"))(new Data_Either.Right([ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                    return discard1(it("inlines inline fragment")(shouldEqual3(Prospero_Parser.parseQuery("{ characters { ... { name age } } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]) ]))))(function () {
                        return discard1(it("inlines inline fragment with type condition")(shouldEqual3(Prospero_Parser.parseQuery("{ characters { ... on Character { name } } }"))(new Data_Either.Right([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ]))))(function () {
                            return discard1(it("drops unknown fragment spread")(shouldEqual3(Prospero_Parser.parseQuery("{ ...Unknown }"))(new Data_Either.Right([  ]))))(function () {
                                return it("executes fragment spread end-to-end")((function () {
                                    var v = Prospero_Parser.parseQuery("fragment F on Character { name } query { character(name: \"Alice\") { ...F } }");
                                    if (v instanceof Data_Either.Left) {
                                        return fail(v.value0);
                                    };
                                    if (v instanceof Data_Either.Right) {
                                        return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("character", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ]))) ])));
                                        });
                                    };
                                    throw new Error("Failed pattern match at Test.Main (line 300, column 9 - line 309, column 16): " + [ v.constructor.name ]);
                                })());
                            });
                        });
                    });
                })))(function () {
                    return discard1(describe("Variables")(discard1(it("substitutes variable in argument")((function () {
                        var vars = fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_InputValue.InputString("Alice")) ]);
                        return shouldEqual4(Prospero_Parser.parseOperation("query($n: String!) { character(name: $n) { name } }")(vars))(new Data_Either.Right({
                            operationType: Prospero_Parser_AST.Query.value,
                            selections: [ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Alice")) ]))([ Prospero_Execution.field("name")([  ]) ]) ]
                        }));
                    })()))(function () {
                        return discard1(it("defaults missing variable to null")(shouldEqual4(Prospero_Parser.parseOperation("query($n: String) { character(name: $n) { name } }")(Data_Map_Internal.empty))(new Data_Either.Right({
                            operationType: Prospero_Parser_AST.Query.value,
                            selections: [ Prospero_Execution.fieldWithArgs("character")(fromFoldable([ new Data_Tuple.Tuple("name", Prospero_InputValue.InputNull.value) ]))([ Prospero_Execution.field("name")([  ]) ]) ]
                        }))))(function () {
                            return it("executes query with variable substitution")((function () {
                                var vars = fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_InputValue.InputString("Alice")) ]);
                                var v = Prospero_Parser.parseOperation("query($n: String!) { character(name: $n) { name age } }")(vars);
                                if (v instanceof Data_Either.Left) {
                                    return fail(v.value0);
                                };
                                if (v instanceof Data_Either.Right) {
                                    return bind(runTestOm(Prospero_RootResolver.executeOperation(testSchema)(v.value0)))(function (result) {
                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("character", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_ResponseValue.IntValue(30)), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ]))) ])));
                                    });
                                };
                                throw new Error("Failed pattern match at Test.Main (line 337, column 9 - line 350, column 16): " + [ v.constructor.name ]);
                            })());
                        });
                    })))(function () {
                        return discard1(describe("Directives")(discard1(it("@skip(if: false) keeps field")(shouldEqual3(Prospero_Parser.parseQuery("{ name @skip(if: false) age }"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]))))(function () {
                            return discard1(it("@include(if: true) keeps field")(shouldEqual3(Prospero_Parser.parseQuery("{ name @include(if: true) age }"))(new Data_Either.Right([ Prospero_Execution.field("name")([  ]), Prospero_Execution.field("age")([  ]) ]))))(function () {
                                return discard1(it("@include(if: false) removes field")(shouldEqual3(Prospero_Parser.parseQuery("{ name @include(if: false) age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ]))))(function () {
                                    return discard1(it("@skip with variable")((function () {
                                        var vars = fromFoldable([ new Data_Tuple.Tuple("s", new Prospero_InputValue.InputBoolean(true)) ]);
                                        return shouldEqual4(Prospero_Parser.parseOperation("query($s: Boolean!) { name @skip(if: $s) age }")(vars))(new Data_Either.Right({
                                            operationType: Prospero_Parser_AST.Query.value,
                                            selections: [ Prospero_Execution.field("age")([  ]) ]
                                        }));
                                    })()))(function () {
                                        return discard1(it("@include with variable")((function () {
                                            var vars = fromFoldable([ new Data_Tuple.Tuple("i", new Prospero_InputValue.InputBoolean(false)) ]);
                                            return shouldEqual4(Prospero_Parser.parseOperation("query($i: Boolean!) { name @include(if: $i) age }")(vars))(new Data_Either.Right({
                                                operationType: Prospero_Parser_AST.Query.value,
                                                selections: [ Prospero_Execution.field("age")([  ]) ]
                                            }));
                                        })()))(function () {
                                            return discard1(it("directive on fragment spread")(shouldEqual3(Prospero_Parser.parseQuery("fragment F on T { name } query { ...F @skip(if: true) age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ]))))(function () {
                                                return it("directive on inline fragment")(shouldEqual3(Prospero_Parser.parseQuery("{ ... @skip(if: true) { name } age }"))(new Data_Either.Right([ Prospero_Execution.field("age")([  ]) ])));
                                            });
                                        });
                                    });
                                });
                            });
                        })))(function () {
                            return discard1(describe("Operation dispatch")(discard1(it("returns Query operation type")((function () {
                                var v = Prospero_Parser.parseOperation("query { name }")(Data_Map_Internal.empty);
                                if (v instanceof Data_Either.Left) {
                                    return fail(v.value0);
                                };
                                if (v instanceof Data_Either.Right) {
                                    return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Query.value);
                                };
                                throw new Error("Failed pattern match at Test.Main (line 390, column 9 - line 392, column 59): " + [ v.constructor.name ]);
                            })()))(function () {
                                return discard1(it("returns Mutation operation type")((function () {
                                    var v = Prospero_Parser.parseOperation("mutation { doThing }")(Data_Map_Internal.empty);
                                    if (v instanceof Data_Either.Left) {
                                        return fail(v.value0);
                                    };
                                    if (v instanceof Data_Either.Right) {
                                        return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Mutation.value);
                                    };
                                    throw new Error("Failed pattern match at Test.Main (line 395, column 9 - line 397, column 62): " + [ v.constructor.name ]);
                                })()))(function () {
                                    return discard1(it("returns Subscription operation type")((function () {
                                        var v = Prospero_Parser.parseOperation("subscription { onEvent }")(Data_Map_Internal.empty);
                                        if (v instanceof Data_Either.Left) {
                                            return fail(v.value0);
                                        };
                                        if (v instanceof Data_Either.Right) {
                                            return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Subscription.value);
                                        };
                                        throw new Error("Failed pattern match at Test.Main (line 400, column 9 - line 402, column 66): " + [ v.constructor.name ]);
                                    })()))(function () {
                                        return discard1(it("shorthand defaults to Query")((function () {
                                            var v = Prospero_Parser.parseOperation("{ name }")(Data_Map_Internal.empty);
                                            if (v instanceof Data_Either.Left) {
                                                return fail(v.value0);
                                            };
                                            if (v instanceof Data_Either.Right) {
                                                return shouldEqual5(v.value0.operationType)(Prospero_Parser_AST.Query.value);
                                            };
                                            throw new Error("Failed pattern match at Test.Main (line 405, column 9 - line 407, column 59): " + [ v.constructor.name ]);
                                        })()))(function () {
                                            return it("executes mutation against mutation step")((function () {
                                                var mutations = {
                                                    greet: pure("hello")
                                                };
                                                var schema = mkSchemaWithMutations(queries)(mutations);
                                                var v = Prospero_Parser.parseOperation("mutation { greet }")(Data_Map_Internal.empty);
                                                if (v instanceof Data_Either.Left) {
                                                    return fail(v.value0);
                                                };
                                                if (v instanceof Data_Either.Right) {
                                                    return bind(runTestOm(Prospero_RootResolver.executeOperation(schema)(v.value0)))(function (result) {
                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("greet", new Prospero_ResponseValue.StringValue("hello")) ])));
                                                    });
                                                };
                                                throw new Error("Failed pattern match at Test.Main (line 412, column 9 - line 417, column 68): " + [ v.constructor.name ]);
                                            })());
                                        });
                                    });
                                });
                            })))(function () {
                                return discard1(describe("Enums")(discard1(it("resolves enum value")((function () {
                                    var step = resolve2(NewHope.value);
                                    return bind(runTestOm(Prospero_Execution.executeStep([  ])(step)))(function (result) {
                                        return shouldEqual1(result)(new Prospero_ResponseValue.EnumValue("NewHope"));
                                    });
                                })()))(function () {
                                    return discard1(it("parses enum as input via FromInputValue")((function () {
                                        var parsed = fromInputValue1(new Prospero_InputValue.InputEnum("Empire"));
                                        return shouldEqual14(parsed)(new Data_Maybe.Just(Empire.value));
                                    })()))(function () {
                                        return discard1(it("rejects unknown enum value")((function () {
                                            var parsed = fromInputValue1(new Prospero_InputValue.InputEnum("Unknown"));
                                            return shouldEqual14(parsed)(Data_Maybe.Nothing.value);
                                        })()))(function () {
                                            return discard1(it("resolves enum in schema field")(bind(runTestOm(Prospero_RootResolver.executeQuery(enumSchema)([ Prospero_Execution.field("episode")([  ]) ])))(function (result) {
                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("episode", new Prospero_ResponseValue.EnumValue("Empire")) ])));
                                            })))(function () {
                                                return it("renders enum SDL")((function () {
                                                    var sdl = Prospero_SDL.toSDL(enumSchema);
                                                    return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Object {", "  episode: Episode!", "}" ]), Data_String_Common.joinWith("\x0a")([ "enum Episode {", "  NewHope", "  Empire", "  Jedi", "}" ]) ]));
                                                })());
                                            });
                                        });
                                    });
                                })))(function () {
                                    return discard1(describe("Unions")(discard1(it("resolves union member")((function () {
                                        var step = resolve1(new AsHuman(alice));
                                        return bind(runTestOm(Prospero_Execution.executeStep([ Prospero_Execution.field("name")([  ]) ])(step)))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])));
                                        });
                                    })()))(function () {
                                        return discard1(it("resolves union in schema field")(bind(runTestOm(Prospero_RootResolver.executeQuery(unionSchema)([ Prospero_Execution.field("search")([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("search", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Bob")) ]))) ])));
                                        })))(function () {
                                            return it("renders union SDL")((function () {
                                                var sdl = Prospero_SDL.toSDL(unionSchema);
                                                return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Object {", "  search: SearchResult!", "}" ]), "union SearchResult = Character | Character" ]));
                                            })());
                                        });
                                    })))(function () {
                                        return discard1(describe("Introspection")(discard1(it("__typename on nested object")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("characters")([ Prospero_Execution.field("__typename")([  ]), Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("characters", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_ResponseValue.StringValue("Character")), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])), new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_ResponseValue.StringValue("Character")), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Bob")) ])) ])) ])));
                                        })))(function () {
                                            return discard1(it("__typename on query root")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__typename")([  ]) ])))(function (result) {
                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_ResponseValue.StringValue("Object")) ])));
                                            })))(function () {
                                                return discard1(it("__schema queryType")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("queryType")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                    return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__schema", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("queryType", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Object")) ]))) ]))) ])));
                                                })))(function () {
                                                    return discard1(it("__schema types includes user and built-in types")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("types")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                        var typeNames = extractTypeNames(result);
                                                        return discard2(shouldEqual6(elem("Object")(typeNames))(true))(function () {
                                                            return discard2(shouldEqual6(elem("Character")(typeNames))(true))(function () {
                                                                return discard2(shouldEqual6(elem("String")(typeNames))(true))(function () {
                                                                    return discard2(shouldEqual6(elem("Int")(typeNames))(true))(function () {
                                                                        return shouldEqual6(elem("Boolean")(typeNames))(true);
                                                                    });
                                                                });
                                                            });
                                                        });
                                                    })))(function () {
                                                        return discard1(it("__type by name")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("__type")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Character")) ]))([ Prospero_Execution.field("kind")([  ]), Prospero_Execution.field("name")([  ]), Prospero_Execution.field("fields")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__type", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("kind", new Prospero_ResponseValue.EnumValue("OBJECT")), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Character")), new Data_Tuple.Tuple("fields", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("age")) ])), new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("name")) ])) ])) ]))) ])));
                                                        })))(function () {
                                                            return discard1(it("__type unknown returns null")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.fieldWithArgs("__type")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Unknown")) ]))([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__type", Prospero_ResponseValue.NullValue.value) ])));
                                                            })))(function () {
                                                                return discard1(it("__schema directives")(bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)([ Prospero_Execution.field("__schema")([ Prospero_Execution.field("directives")([ Prospero_Execution.field("name")([  ]) ]) ]) ])))(function (result) {
                                                                    var directiveNames = extractDirectiveNames(result);
                                                                    return discard2(shouldEqual6(elem("skip")(directiveNames))(true))(function () {
                                                                        return shouldEqual6(elem("include")(directiveNames))(true);
                                                                    });
                                                                })))(function () {
                                                                    return it("end-to-end parsed __typename query")((function () {
                                                                        var v = Prospero_Parser.parseQuery("{ characters { __typename name } }");
                                                                        if (v instanceof Data_Either.Left) {
                                                                            return fail(v.value0);
                                                                        };
                                                                        if (v instanceof Data_Either.Right) {
                                                                            return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("characters", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_ResponseValue.StringValue("Character")), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])), new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_ResponseValue.StringValue("Character")), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Bob")) ])) ])) ])));
                                                                            });
                                                                        };
                                                                        throw new Error("Failed pattern match at Test.Main (line 560, column 9 - line 571, column 16): " + [ v.constructor.name ]);
                                                                    })());
                                                                });
                                                            });
                                                        });
                                                    });
                                                });
                                            });
                                        })))(function () {
                                            return discard1(describe("End-to-end")(discard1(it("parses and executes a query")((function () {
                                                var v = Prospero_Parser.parseQuery("{ character(name: \"Alice\") { name age } }");
                                                if (v instanceof Data_Either.Left) {
                                                    return fail(v.value0);
                                                };
                                                if (v instanceof Data_Either.Right) {
                                                    return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("character", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_ResponseValue.IntValue(30)), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ]))) ])));
                                                    });
                                                };
                                                throw new Error("Failed pattern match at Test.Main (line 575, column 9 - line 588, column 16): " + [ v.constructor.name ]);
                                            })()))(function () {
                                                return it("parses and executes a list query")((function () {
                                                    var v = Prospero_Parser.parseQuery("{ characters { name } }");
                                                    if (v instanceof Data_Either.Left) {
                                                        return fail(v.value0);
                                                    };
                                                    if (v instanceof Data_Either.Right) {
                                                        return bind(runTestOm(Prospero_RootResolver.executeQuery(testSchema)(v.value0)))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("characters", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])), new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Bob")) ])) ])) ])));
                                                        });
                                                    };
                                                    throw new Error("Failed pattern match at Test.Main (line 591, column 9 - line 602, column 16): " + [ v.constructor.name ]);
                                                })());
                                            })))(function () {
                                                return discard1(describe("ID scalar")(discard1(it("resolves ID field")((function () {
                                                    var schema = mkSchema({
                                                        id: pure("abc-123")
                                                    });
                                                    return bind(runTestOm(Prospero_RootResolver.executeQuery(schema)([ Prospero_Execution.field("id")([  ]) ])))(function (result) {
                                                        return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("id", new Prospero_ResponseValue.StringValue("abc-123")) ])));
                                                    });
                                                })()))(function () {
                                                    return discard1(it("renders ID in SDL")((function () {
                                                        var sdl = Prospero_SDL.toSDL(idSchema);
                                                        return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Object {", "  userId: ID!", "}" ]) ]));
                                                    })()))(function () {
                                                        return discard1(it("parses ID as argument from string")((function () {
                                                            var parsed = fromInputValue(new Prospero_InputValue.InputString("abc"));
                                                            return shouldEqual7(parsed)(new Data_Maybe.Just("abc"));
                                                        })()))(function () {
                                                            return it("parses ID as argument from int")((function () {
                                                                var parsed = fromInputValue(new Prospero_InputValue.InputInt(42));
                                                                return shouldEqual7(parsed)(new Data_Maybe.Just("42"));
                                                            })());
                                                        });
                                                    });
                                                })))(function () {
                                                    return discard1(describe("Interfaces")(discard1(it("resolves interface type")((function () {
                                                        var node = {
                                                            id: "node-1",
                                                            label: "Test"
                                                        };
                                                        var step = resolve(node);
                                                        return bind(runTestOm(Prospero_Execution.executeStep([ Prospero_Execution.field("id")([  ]), Prospero_Execution.field("label")([  ]) ])(step)))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("id", new Prospero_ResponseValue.StringValue("node-1")), new Data_Tuple.Tuple("label", new Prospero_ResponseValue.StringValue("Test")) ])));
                                                        });
                                                    })()))(function () {
                                                        return discard1(it("renders interface SDL")((function () {
                                                            var sdl = Prospero_SDL.toSDL(nodeSchema);
                                                            return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Object {", "  node: Node!", "}" ]), Data_String_Common.joinWith("\x0a")([ "interface Node {", "  id: ID!", "  label: String!", "}" ]) ]));
                                                        })()))(function () {
                                                            return it("introspects interface as INTERFACE kind")(bind(runTestOm(Prospero_RootResolver.executeQuery(nodeSchema)([ Prospero_Execution.fieldWithArgs("__type")(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_InputValue.InputString("Node")) ]))([ Prospero_Execution.field("kind")([  ]), Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__type", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("kind", new Prospero_ResponseValue.EnumValue("INTERFACE")), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Node")) ]))) ])));
                                                            }));
                                                        });
                                                    })))(function () {
                                                        return discard1(describe("Custom scalars")(discard1(it("resolves custom scalar")(bind(runTestOm(Prospero_RootResolver.executeQuery(dateSchema)([ Prospero_Execution.field("date")([  ]) ])))(function (result) {
                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("date", new Prospero_ResponseValue.StringValue("2024-01-01")) ])));
                                                        })))(function () {
                                                            return it("renders custom scalar in SDL")((function () {
                                                                var sdl = Prospero_SDL.toSDL(dateSchema);
                                                                return shouldEqual2(sdl)(Data_String_Common.joinWith("\x0a\x0a")([ Data_String_Common.joinWith("\x0a")([ "type Object {", "  date: DateTime!", "}" ]), "scalar DateTime" ]));
                                                            })());
                                                        })))(function () {
                                                            return discard1(describe("GraphQL errors")(discard1(it("creates basic error")((function () {
                                                                var err = Prospero_GraphQLError.mkError("Something went wrong");
                                                                return discard2(shouldEqual2(err.message)("Something went wrong"))(function () {
                                                                    return discard2(shouldEqual8(err.path)([  ]))(function () {
                                                                        return shouldEqual9(err.locations)([  ]);
                                                                    });
                                                                });
                                                            })()))(function () {
                                                                return discard1(it("creates error with path")((function () {
                                                                    var err = Prospero_GraphQLError.mkErrorAt("Not found")([ new Prospero_GraphQLError.PathField("user"), new Prospero_GraphQLError.PathField("name") ]);
                                                                    return shouldEqual8(err.path)([ new Prospero_GraphQLError.PathField("user"), new Prospero_GraphQLError.PathField("name") ]);
                                                                })()))(function () {
                                                                    return discard1(it("converts error to response value")((function () {
                                                                        var err = Prospero_GraphQLError.mkError("test error");
                                                                        var rv = Prospero_GraphQLError.errorToResponseValue(err);
                                                                        return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("message", new Prospero_ResponseValue.StringValue("test error")) ])));
                                                                    })()))(function () {
                                                                        return discard1(it("converts error with path to response value")((function () {
                                                                            var err = Prospero_GraphQLError.mkErrorAt("fail")([ new Prospero_GraphQLError.PathField("x"), new Prospero_GraphQLError.PathIndex(0) ]);
                                                                            var rv = Prospero_GraphQLError.errorToResponseValue(err);
                                                                            return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("message", new Prospero_ResponseValue.StringValue("fail")), new Data_Tuple.Tuple("path", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.StringValue("x"), new Prospero_ResponseValue.IntValue(0) ])) ])));
                                                                        })()))(function () {
                                                                            return discard1(it("creates response with data only")((function () {
                                                                                var resp = Prospero_GraphQLError.mkResponse(new Prospero_ResponseValue.StringValue("ok"));
                                                                                return discard2(shouldEqual1(resp.data)(new Prospero_ResponseValue.StringValue("ok")))(function () {
                                                                                    return shouldEqual10(resp.errors)([  ]);
                                                                                });
                                                                            })()))(function () {
                                                                                return discard1(it("creates error-only response")((function () {
                                                                                    var resp = Prospero_GraphQLError.mkErrorResponse([ Prospero_GraphQLError.mkError("bad") ]);
                                                                                    return discard2(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                        return shouldEqual11(Data_Array.length(resp.errors))(1);
                                                                                    });
                                                                                })()))(function () {
                                                                                    return discard1(it("serializes response to value")((function () {
                                                                                        var resp = Prospero_GraphQLError.mkResponse(new Prospero_ResponseValue.StringValue("ok"));
                                                                                        var rv = Prospero_GraphQLError.responseToResponseValue(resp);
                                                                                        return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("data", new Prospero_ResponseValue.StringValue("ok")) ])));
                                                                                    })()))(function () {
                                                                                        return it("serializes error response includes errors array")((function () {
                                                                                            var resp = Prospero_GraphQLError.mkErrorResponse([ Prospero_GraphQLError.mkError("bad") ]);
                                                                                            var rv = Prospero_GraphQLError.responseToResponseValue(resp);
                                                                                            return shouldEqual1(rv)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("data", Prospero_ResponseValue.NullValue.value), new Data_Tuple.Tuple("errors", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("message", new Prospero_ResponseValue.StringValue("bad")) ])) ])) ])));
                                                                                        })());
                                                                                    });
                                                                                });
                                                                            });
                                                                        });
                                                                    });
                                                                });
                                                            })))(function () {
                                                                return discard1(describe("Validation")(discard1(it("validates depth within limit")((function () {
                                                                    var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([  ]) ]) ];
                                                                    var errors = Prospero_Validation.validate([ Prospero_Validation.validateDepth(5) ])(sels)(dummyType);
                                                                    return shouldEqual10(errors)([  ]);
                                                                })()))(function () {
                                                                    return discard1(it("rejects query exceeding depth limit")((function () {
                                                                        var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([ Prospero_Execution.field("c")([ Prospero_Execution.field("d")([  ]) ]) ]) ]) ];
                                                                        var errors = Prospero_Validation.validate([ Prospero_Validation.validateDepth(2) ])(sels)(dummyType);
                                                                        return shouldEqual11(Data_Array.length(errors))(1);
                                                                    })()))(function () {
                                                                        return discard1(it("validates field count within limit")((function () {
                                                                            var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]) ];
                                                                            var errors = Prospero_Validation.validate([ Prospero_Validation.validateFieldCount(10) ])(sels)(dummyType);
                                                                            return shouldEqual10(errors)([  ]);
                                                                        })()))(function () {
                                                                            return discard1(it("rejects query exceeding field count limit")((function () {
                                                                                var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]), Prospero_Execution.field("c")([  ]) ];
                                                                                var errors = Prospero_Validation.validate([ Prospero_Validation.validateFieldCount(2) ])(sels)(dummyType);
                                                                                return shouldEqual11(Data_Array.length(errors))(1);
                                                                            })()))(function () {
                                                                                return discard1(it("validates complexity within limit")((function () {
                                                                                    var sels = [ Prospero_Execution.field("name")([  ]) ];
                                                                                    var errors = Prospero_Validation.validate([ Prospero_Validation.validateComplexity(100) ])(sels)(dummyType);
                                                                                    return shouldEqual10(errors)([  ]);
                                                                                })()))(function () {
                                                                                    return it("combines multiple validation rules")((function () {
                                                                                        var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([ Prospero_Execution.field("c")([ Prospero_Execution.field("d")([  ]) ]) ]) ]) ];
                                                                                        var errors = Prospero_Validation.validate([ Prospero_Validation.validateDepth(2), Prospero_Validation.validateFieldCount(2) ])(sels)(dummyType);
                                                                                        return shouldEqual11(Data_Array.length(errors))(2);
                                                                                    })());
                                                                                });
                                                                            });
                                                                        });
                                                                    });
                                                                })))(function () {
                                                                    return discard1(describe("Wrappers")(discard1(it("maxDepth wrapper rejects deep queries")((function () {
                                                                        var wrapper = Prospero_Wrapper.maxDepth(2);
                                                                        if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                            var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([ Prospero_Execution.field("c")([  ]) ]) ]) ];
                                                                            var errors = wrapper.value0(function (v) {
                                                                                return [  ];
                                                                            })(sels);
                                                                            return shouldEqual11(Data_Array.length(errors))(1);
                                                                        };
                                                                        return fail("Expected WrapValidation");
                                                                    })()))(function () {
                                                                        return discard1(it("maxDepth wrapper allows shallow queries")((function () {
                                                                            var wrapper = Prospero_Wrapper.maxDepth(5);
                                                                            if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                                var sels = [ Prospero_Execution.field("a")([ Prospero_Execution.field("b")([  ]) ]) ];
                                                                                var errors = wrapper.value0(function (v) {
                                                                                    return [  ];
                                                                                })(sels);
                                                                                return shouldEqual10(errors)([  ]);
                                                                            };
                                                                            return fail("Expected WrapValidation");
                                                                        })()))(function () {
                                                                            return discard1(it("maxFields wrapper rejects too many fields")((function () {
                                                                                var wrapper = Prospero_Wrapper.maxFields(2);
                                                                                if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                                    var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]), Prospero_Execution.field("c")([  ]) ];
                                                                                    var errors = wrapper.value0(function (v) {
                                                                                        return [  ];
                                                                                    })(sels);
                                                                                    return shouldEqual11(Data_Array.length(errors))(1);
                                                                                };
                                                                                return fail("Expected WrapValidation");
                                                                            })()))(function () {
                                                                                return it("maxFields wrapper allows within limit")((function () {
                                                                                    var wrapper = Prospero_Wrapper.maxFields(10);
                                                                                    if (wrapper instanceof Prospero_Wrapper.WrapValidation) {
                                                                                        var sels = [ Prospero_Execution.field("a")([  ]), Prospero_Execution.field("b")([  ]) ];
                                                                                        var errors = wrapper.value0(function (v) {
                                                                                            return [  ];
                                                                                        })(sels);
                                                                                        return shouldEqual10(errors)([  ]);
                                                                                    };
                                                                                    return fail("Expected WrapValidation");
                                                                                })());
                                                                            });
                                                                        });
                                                                    })))(function () {
                                                                        return discard1(describe("Schema transforms")(discard1(it("renames a type")((function () {
                                                                            var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.renameType("Object")("Query") ])(testSchema);
                                                                            if (transformed.query instanceof Prospero_Types.NonNullType && transformed.query.value0 instanceof Prospero_Types.NamedType) {
                                                                                return shouldEqual2(transformed.query.value0.value0.name)("Query");
                                                                            };
                                                                            return fail("Expected NonNullType NamedType");
                                                                        })()))(function () {
                                                                            return discard1(it("renames a field")((function () {
                                                                                var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.renameField("Object")("characters")("heroes") ])(testSchema);
                                                                                if (transformed.query instanceof Prospero_Types.NonNullType && transformed.query.value0 instanceof Prospero_Types.NamedType) {
                                                                                    var names = map(function (v) {
                                                                                        return v.name;
                                                                                    })(transformed.query.value0.value0.fields);
                                                                                    return discard2(shouldEqual6(elem("heroes")(names))(true))(function () {
                                                                                        return shouldEqual6(elem("characters")(names))(false);
                                                                                    });
                                                                                };
                                                                                return fail("Expected NonNullType NamedType");
                                                                            })()))(function () {
                                                                                return discard1(it("excludes a field")((function () {
                                                                                    var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.excludeField("Object")("characters") ])(testSchema);
                                                                                    if (transformed.query instanceof Prospero_Types.NonNullType && transformed.query.value0 instanceof Prospero_Types.NamedType) {
                                                                                        var names = map(function (v) {
                                                                                            return v.name;
                                                                                        })(transformed.query.value0.value0.fields);
                                                                                        return shouldEqual6(elem("characters")(names))(false);
                                                                                    };
                                                                                    return fail("Expected NonNullType NamedType");
                                                                                })()))(function () {
                                                                                    return discard1(it("executes with renamed type (step updated)")((function () {
                                                                                        var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.renameType("Object")("Query") ])(testSchema);
                                                                                        return bind(runTestOm(Prospero_RootResolver.executeQuery(transformed)([ Prospero_Execution.field("__typename")([  ]) ])))(function (result) {
                                                                                            return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("__typename", new Prospero_ResponseValue.StringValue("Query")) ])));
                                                                                        });
                                                                                    })()))(function () {
                                                                                        return it("executes with excluded field (step updated)")((function () {
                                                                                            var transformed = Prospero_SchemaTransform.transformSchema([ Prospero_SchemaTransform.excludeField("Object")("characters") ])(testSchema);
                                                                                            return bind(runTestOm(Prospero_RootResolver.executeQuery(transformed)([ Prospero_Execution.field("characters")([ Prospero_Execution.field("name")([  ]) ]) ])))(function (result) {
                                                                                                return shouldEqual1(result)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("characters", Prospero_ResponseValue.NullValue.value) ])));
                                                                                            });
                                                                                        })());
                                                                                    });
                                                                                });
                                                                            });
                                                                        })))(function () {
                                                                            return discard1(describe("HTTP adapter")(discard1(it("decodes a valid request")((function () {
                                                                                var reqVal = new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("query", new Prospero_ResponseValue.StringValue("{ name }")) ]));
                                                                                var v = Prospero_Http.decodeRequest(reqVal);
                                                                                if (v instanceof Data_Either.Left) {
                                                                                    return fail(v.value0);
                                                                                };
                                                                                if (v instanceof Data_Either.Right) {
                                                                                    return discard2(shouldEqual2(v.value0.query)("{ name }"))(function () {
                                                                                        return discard2(shouldEqual12(v.value0.operationName)(Data_Maybe.Nothing.value))(function () {
                                                                                            return shouldEqual13(v.value0.variables)(Data_Maybe.Nothing.value);
                                                                                        });
                                                                                    });
                                                                                };
                                                                                throw new Error("Failed pattern match at Test.Main (line 853, column 9 - line 858, column 48): " + [ v.constructor.name ]);
                                                                            })()))(function () {
                                                                                return discard1(it("decodes request with variables")((function () {
                                                                                    var reqVal = new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("query", new Prospero_ResponseValue.StringValue("query($n: String!) { character(name: $n) { name } }")), new Data_Tuple.Tuple("variables", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_ResponseValue.StringValue("Alice")) ]))) ]));
                                                                                    var v = Prospero_Http.decodeRequest(reqVal);
                                                                                    if (v instanceof Data_Either.Left) {
                                                                                        return fail(v.value0);
                                                                                    };
                                                                                    if (v instanceof Data_Either.Right) {
                                                                                        return discard2(shouldEqual2(v.value0.query)("query($n: String!) { character(name: $n) { name } }"))(function () {
                                                                                            if (v.value0.variables instanceof Data_Maybe.Nothing) {
                                                                                                return fail("Expected variables");
                                                                                            };
                                                                                            if (v.value0.variables instanceof Data_Maybe.Just) {
                                                                                                return shouldEqual11(Data_Map_Internal.size(v.value0.variables.value0))(1);
                                                                                            };
                                                                                            throw new Error("Failed pattern match at Test.Main (line 872, column 13 - line 874, column 57): " + [ v.value0.variables.constructor.name ]);
                                                                                        });
                                                                                    };
                                                                                    throw new Error("Failed pattern match at Test.Main (line 868, column 9 - line 874, column 57): " + [ v.constructor.name ]);
                                                                                })()))(function () {
                                                                                    return discard1(it("rejects invalid request")((function () {
                                                                                        var v = Prospero_Http.decodeRequest(new Prospero_ResponseValue.StringValue("not an object"));
                                                                                        if (v instanceof Data_Either.Left) {
                                                                                            return pure1(Data_Unit.unit);
                                                                                        };
                                                                                        if (v instanceof Data_Either.Right) {
                                                                                            return fail("Expected error");
                                                                                        };
                                                                                        throw new Error("Failed pattern match at Test.Main (line 877, column 9 - line 879, column 43): " + [ v.constructor.name ]);
                                                                                    })()))(function () {
                                                                                        return discard1(it("executes a request end-to-end")((function () {
                                                                                            var req = {
                                                                                                query: "{ characters { name } }",
                                                                                                operationName: Data_Maybe.Nothing.value,
                                                                                                variables: Data_Maybe.Nothing.value
                                                                                            };
                                                                                            return bind(runTestOm(Prospero_Http.executeRequest(testSchema)(req)))(function (resp) {
                                                                                                return discard2(shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("characters", new Prospero_ResponseValue.ListValue([ new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ])), new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Bob")) ])) ])) ]))))(function () {
                                                                                                    return shouldEqual10(resp.errors)([  ]);
                                                                                                });
                                                                                            });
                                                                                        })()))(function () {
                                                                                            return discard1(it("returns error for invalid query")((function () {
                                                                                                var req = {
                                                                                                    query: "{ invalid syntax !@#",
                                                                                                    operationName: Data_Maybe.Nothing.value,
                                                                                                    variables: Data_Maybe.Nothing.value
                                                                                                };
                                                                                                return bind(runTestOm(Prospero_Http.executeRequest(testSchema)(req)))(function (resp) {
                                                                                                    return discard2(shouldEqual1(resp.data)(Prospero_ResponseValue.NullValue.value))(function () {
                                                                                                        return shouldEqual6(Data_Array.length(resp.errors) > 0)(true);
                                                                                                    });
                                                                                                });
                                                                                            })()))(function () {
                                                                                                return discard1(it("executes request with variables")((function () {
                                                                                                    var req = {
                                                                                                        query: "query($n: String!) { character(name: $n) { name age } }",
                                                                                                        operationName: Data_Maybe.Nothing.value,
                                                                                                        variables: new Data_Maybe.Just(fromFoldable([ new Data_Tuple.Tuple("n", new Prospero_InputValue.InputString("Alice")) ]))
                                                                                                    };
                                                                                                    return bind(runTestOm(Prospero_Http.executeRequest(testSchema)(req)))(function (resp) {
                                                                                                        return shouldEqual1(resp.data)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("character", new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("age", new Prospero_ResponseValue.IntValue(30)), new Data_Tuple.Tuple("name", new Prospero_ResponseValue.StringValue("Alice")) ]))) ])));
                                                                                                    });
                                                                                                })()))(function () {
                                                                                                    return it("encodes response to value")((function () {
                                                                                                        var resp = Prospero_GraphQLError.mkResponse(new Prospero_ResponseValue.IntValue(42));
                                                                                                        var encoded = Prospero_Http.encodeResponse(resp);
                                                                                                        return shouldEqual1(encoded)(new Prospero_ResponseValue.ObjectValue(fromFoldable([ new Data_Tuple.Tuple("data", new Prospero_ResponseValue.IntValue(42)) ])));
                                                                                                    })());
                                                                                                });
                                                                                            });
                                                                                        });
                                                                                    });
                                                                                });
                                                                            })))(function () {
                                                                                return describe("SDL improvements")(discard1(it("renders interface type in SDL")((function () {
                                                                                    var sdl = Prospero_SDL.toSDL(nodeSchema);
                                                                                    return shouldEqual6(contains("interface Node")(sdl))(true);
                                                                                })()))(function () {
                                                                                    return discard1(it("renders custom scalar in SDL")((function () {
                                                                                        var sdl = Prospero_SDL.toSDL(dateSchema);
                                                                                        return shouldEqual6(contains("scalar DateTime")(sdl))(true);
                                                                                    })()))(function () {
                                                                                        return discard1(it("does not render built-in scalars")((function () {
                                                                                            var sdl = Prospero_SDL.toSDL(testSchema);
                                                                                            return discard2(shouldEqual6(contains("scalar String")(sdl))(false))(function () {
                                                                                                return shouldEqual6(contains("scalar Int")(sdl))(false);
                                                                                            });
                                                                                        })()))(function () {
                                                                                            return it("renders deprecation on fields")((function () {
                                                                                                var sdl = Prospero_SDL.toSDL(testSchema);
                                                                                                return shouldEqual6(contains("@deprecated")(sdl))(false);
                                                                                            })());
                                                                                        });
                                                                                    });
                                                                                }));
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
}))));
export {
    alice,
    bob,
    NewHope,
    Empire,
    Jedi,
    AsHuman,
    AsDroid,
    queries,
    testSchema,
    enumSchema,
    unionSchema,
    testResolve,
    main,
    idSchema,
    nodeSchema,
    dateSchema,
    dummyType,
    contains,
    expectedSDL,
    extractTypeNames,
    extractDirectiveNames,
    runTestOm,
    genericEpisode_,
    eqEpisode,
    showEpisode,
    fromInputValueEpisode,
    genericSearchResult_
};
