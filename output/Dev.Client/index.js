import * as $foreign from "./foreign.js";
import * as Control_Bind from "../Control.Bind/index.js";
import * as Data_Array from "../Data.Array/index.js";
import * as Data_Functor from "../Data.Functor/index.js";
import * as Data_Monoid from "../Data.Monoid/index.js";
import * as Data_Show from "../Data.Show/index.js";
import * as Effect_Aff from "../Effect.Aff/index.js";
import * as Effect_Class from "../Effect.Class/index.js";
import * as Prospero_Client from "../Prospero.Client/index.js";
import * as Yoga_JSON from "../Yoga.JSON/index.js";
var show = /* #__PURE__ */ Data_Show.show(Data_Show.showInt);
var intercalate = /* #__PURE__ */ Data_Array.intercalate(Data_Monoid.monoidString);
var map = /* #__PURE__ */ Data_Functor.map(Data_Functor.functorArray);
var readForeignRecord = /* #__PURE__ */ Yoga_JSON.readForeignRecord();
var liftEffect = /* #__PURE__ */ Effect_Class.liftEffect(Effect_Aff.monadEffectAff);
var render = function (r) {
    var renderChar = function (c) {
        return "  - " + (c.name + (" (age " + (show(c.age) + ")")));
    };
    return intercalate("\x0a")([ "hello: " + r.hello, "", "characters:", intercalate("\x0a")(map(renderChar)(r.characters)) ]);
};
var main = /* #__PURE__ */ Effect_Aff.launchAff_(/* #__PURE__ */ Control_Bind.bind(Effect_Aff.bindAff)(/* #__PURE__ */ Prospero_Client.runSelection(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "data";
    }
})(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "characters";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "age";
    }
})(Yoga_JSON.readForeignInt)(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "name";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())()())))(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "hello";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()())()()))(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "errors";
    }
})(/* #__PURE__ */ Yoga_JSON.readForeignMaybe(/* #__PURE__ */ Yoga_JSON.readForeignArray(/* #__PURE__ */ readForeignRecord(/* #__PURE__ */ Yoga_JSON.readForeignFieldsCons({
    reflectSymbol: function () {
        return "message";
    }
})(Yoga_JSON.readForeignString)(Yoga_JSON.readForeignFieldsNilRowRo)()()))))(Yoga_JSON.readForeignFieldsNilRowRo)()())()()))("/graphql")(/* #__PURE__ */ Prospero_Client.query()()()()({
    reflectSymbol: function () {
        return "hello characters { name age }";
    }
})))(function (result) {
    return liftEffect($foreign.setResult(render(result.data)));
}));
export {
    setResult
} from "./foreign.js";
export {
    main,
    render
};
