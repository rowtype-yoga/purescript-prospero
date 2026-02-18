-- @inline export packages always
-- @inline export pursVersion always
-- @inline export spagoVersion always
module Spago.Generated.BuildInfo where

packages :: { "prospero" :: String, "yoga-om-layer" :: String }
packages =
  { "prospero": "0.0.0"
  , "yoga-om-layer": "1.1.1"
  }

pursVersion :: String
pursVersion = "0.15.15"

spagoVersion :: String
spagoVersion = "1.0.3"
