module Prospero.Codegen.Main where

import Prelude

import Data.Array as Array
import Effect (Effect)
import Effect.Console (log, error)
import Node.Encoding (Encoding(..))
import Node.FS.Sync (readTextFile, writeTextFile)
import Node.Process (argv)
import Prospero.Codegen (generateModule)

main :: Effect Unit
main = do
  args <- argv
  case Array.drop 2 args of
    [ schemaPath, moduleName, outPath ] -> do
      sdl <- readTextFile UTF8 schemaPath
      let result = generateModule moduleName sdl
      writeTextFile UTF8 outPath result
      log $ "Generated " <> outPath
    [ schemaPath, moduleName ] -> do
      sdl <- readTextFile UTF8 schemaPath
      let result = generateModule moduleName sdl
      log result
    _ ->
      error "Usage: prospero-codegen <schema.graphql> <Module.Name> [output.purs]"
