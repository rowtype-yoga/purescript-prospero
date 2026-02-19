import * as Data_Generic_Rep from "../Data.Generic.Rep/index.js";
import * as Prospero_Client from "../Prospero.Client/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
var readForeignRecord = /* #__PURE__ */ Yoga_JSON.readForeignRecord();
var Human = function (x) {
    return x;
};
var Droid = function (x) {
    return x;
};
var H = /* #__PURE__ */ (function () {
    function H(value0) {
        this.value0 = value0;
    };
    H.create = function (value0) {
        return new H(value0);
    };
    return H;
})();
var D = /* #__PURE__ */ (function () {
    function D(value0) {
        this.value0 = value0;
    };
    D.create = function (value0) {
        return new D(value0);
    };
    return D;
})();
var newtypeHuman_ = {
    Coercible0: function () {
        return undefined;
    }
};
var newtypeDroid_ = {
    Coercible0: function () {
        return undefined;
    }
};
var isGqlUnion$34SR$34SR = {};
var isGqlObject$34Human$34Human = {};
var isGqlObject$34Droid$34Droid = {};
var genericSR_ = {
    to: function (x) {
        if (x instanceof Data_Generic_Rep.Inl) {
            return new H(x.value0);
        };
        if (x instanceof Data_Generic_Rep.Inr) {
            return new D(x.value0);
        };
        throw new Error("Failed pattern match at Test.Evil8Type2 (line 16, column 1 - line 16, column 29): " + [ x.constructor.name ]);
    },
    from: function (x) {
        if (x instanceof H) {
            return new Data_Generic_Rep.Inl(x.value0);
        };
        if (x instanceof D) {
            return new Data_Generic_Rep.Inr(x.value0);
        };
        throw new Error("Failed pattern match at Test.Evil8Type2 (line 16, column 1 - line 16, column 29): " + [ x.constructor.name ]);
    }
};
var test = /* #__PURE__ */ Prospero_Client.runQuery()()()()()(/* #__PURE__ */ Yoga_JSON.writeForeignRecord()(Yoga_JSON.writeForeignFieldsNilRowR))(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "data";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "search";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "name";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(Yoga_JSON.readForeignString))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(Yoga_JSON.readForeignFieldsNilRowRo)()())))(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "errors";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "message";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()()))))(Yoga_JSON.readForeignFieldsNilRowRo)()())()()))({
    reflectSymbol: function () {
        return "search { ...on Human { name } }";
    }
})("")({});
export {
    Human,
    Droid,
    H,
    D,
    test,
    newtypeHuman_,
    isGqlObject$34Human$34Human,
    newtypeDroid_,
    isGqlObject$34Droid$34Droid,
    genericSR_,
    isGqlUnion$34SR$34SR
};
