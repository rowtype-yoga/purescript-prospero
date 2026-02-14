module Prospero.Parser.GraphQL
  ( parseDocument
  , parseSelectionSet
  ) where

import Prelude

import Control.Alt ((<|>))
import Control.Lazy (defer)
import Data.Array as Array
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.String.CodeUnits as SCU
import Prospero.Parser.AST (Argument, Definition(..), Document(..), Field, GqlValue(..), Selection(..))
import Prospero.Parser.Monad (Parser, char, eof, fail, many, many1, optional, satisfy, skipWhitespace, string, try)

parseDocument :: Parser Document
parseDocument = do
  skipWhitespace
  defs <- many1 parseDefinition
  skipWhitespace
  eof
  pure (Document defs)

parseDefinition :: Parser Definition
parseDefinition = defer \_ ->
  parseOperationDef <|> parseShorthandDef

parseOperationDef :: Parser Definition
parseOperationDef = do
  op <- parseName
  case op of
    "query" -> do
      skipWhitespace
      name <- optional (try parseName)
      skipWhitespace
      sels <- parseSelectionSet
      pure (QueryDef name sels)
    "mutation" -> do
      skipWhitespace
      name <- optional (try parseName)
      skipWhitespace
      sels <- parseSelectionSet
      pure (MutationDef name sels)
    _ -> fail ("Unknown operation type: " <> op)

parseShorthandDef :: Parser Definition
parseShorthandDef = do
  sels <- parseSelectionSet
  pure (ShorthandDef sels)

parseSelectionSet :: Parser (Array Selection)
parseSelectionSet = defer \_ -> do
  _ <- char '{'
  skipWhitespace
  sels <- many1 parseSelection
  skipWhitespace
  _ <- char '}'
  skipWhitespace
  pure sels

parseSelection :: Parser Selection
parseSelection = defer \_ -> do
  field <- parseField
  pure (FieldSelection field)

parseField :: Parser Field
parseField = defer \_ -> do
  nameOrAlias <- parseName
  skipWhitespace
  aliasAndName <- optional (try parseAlias)
  let
    { alias, name } = case aliasAndName of
      Just actualName -> { alias: Just nameOrAlias, name: actualName }
      Nothing -> { alias: Nothing, name: nameOrAlias }
  skipWhitespace
  arguments <- parseArguments <|> pure []
  skipWhitespace
  selections <- parseSelectionSet <|> pure []
  skipWhitespace
  pure { alias, name, arguments, selections }

parseAlias :: Parser String
parseAlias = do
  _ <- char ':'
  skipWhitespace
  parseName

parseArguments :: Parser (Array Argument)
parseArguments = defer \_ -> do
  _ <- char '('
  skipWhitespace
  args <- many1 parseArgument
  skipWhitespace
  _ <- char ')'
  skipWhitespace
  pure args

parseArgument :: Parser Argument
parseArgument = defer \_ -> do
  name <- parseName
  skipWhitespace
  _ <- char ':'
  skipWhitespace
  value <- parseValue
  skipWhitespace
  pure { name, value }

parseValue :: Parser GqlValue
parseValue = defer \_ ->
  parseStringValue
    <|> parseNumberValue
    <|> parseBooleanValue
    <|> parseNullValue
    <|> parseListValue
    <|> parseObjectValue
    <|> parseVariableValue
    <|> parseEnumValue

parseStringValue :: Parser GqlValue
parseStringValue = do
  _ <- char '"'
  chars <- many (parseStringChar)
  _ <- char '"'
  pure (GqlStringValue (SCU.fromCharArray chars))

parseStringChar :: Parser Char
parseStringChar =
  parseEscapedChar <|> satisfy (\c -> c /= '"' && c /= '\\')

parseEscapedChar :: Parser Char
parseEscapedChar = do
  _ <- char '\\'
  c <- satisfy (const true)
  pure case c of
    'n' -> '\n'
    't' -> '\t'
    'r' -> '\r'
    _ -> c

parseNumberValue :: Parser GqlValue
parseNumberValue = do
  neg <- optional (char '-')
  digits <- many1 (satisfy isDigit)
  let
    intStr = case neg of
      Just _ -> "-" <> SCU.fromCharArray digits
      Nothing -> SCU.fromCharArray digits
  frac <- optional parseFraction
  case frac of
    Just fracStr -> case Int.toNumber <$> Int.fromString intStr of
      Just _ -> case Int.fromString (SCU.fromCharArray fracStr) of
        Just fracInt -> do
          let fracLen = Array.length fracStr
          let divisor = Int.toNumber (pow10 fracLen)
          let
            whole = case Int.fromString intStr of
              Just n -> Int.toNumber n
              Nothing -> 0.0
          let sign = if whole < 0.0 then -1.0 else 1.0
          pure (GqlFloatValue (whole + sign * Int.toNumber fracInt / divisor))
        Nothing -> fail "Invalid number"
      Nothing -> fail "Invalid number"
    Nothing -> case Int.fromString intStr of
      Just n -> pure (GqlIntValue n)
      Nothing -> fail "Invalid integer"

parseFraction :: Parser (Array Char)
parseFraction = do
  _ <- char '.'
  many1 (satisfy isDigit)

pow10 :: Int -> Int
pow10 n
  | n <= 0 = 1
  | otherwise = 10 * pow10 (n - 1)

parseBooleanValue :: Parser GqlValue
parseBooleanValue =
  (GqlBooleanValue true <$ try (string "true" <* notFollowedByNameChar))
    <|> (GqlBooleanValue false <$ try (string "false" <* notFollowedByNameChar))

parseNullValue :: Parser GqlValue
parseNullValue = GqlNullValue <$ try (string "null" <* notFollowedByNameChar)

notFollowedByNameChar :: Parser Unit
notFollowedByNameChar = do
  next <- optional (try (satisfy isNameChar))
  case next of
    Just _ -> fail "Expected end of keyword"
    Nothing -> pure unit

parseListValue :: Parser GqlValue
parseListValue = defer \_ -> do
  _ <- char '['
  skipWhitespace
  values <- many do
    v <- parseValue
    skipWhitespace
    pure v
  _ <- char ']'
  pure (GqlListValue values)

parseObjectValue :: Parser GqlValue
parseObjectValue = defer \_ -> do
  _ <- char '{'
  skipWhitespace
  fields <- many do
    name <- parseName
    skipWhitespace
    _ <- char ':'
    skipWhitespace
    value <- parseValue
    skipWhitespace
    pure { name, value }
  _ <- char '}'
  pure (GqlObjectValue fields)

parseVariableValue :: Parser GqlValue
parseVariableValue = do
  _ <- char '$'
  name <- parseName
  pure (GqlVariableValue name)

parseEnumValue :: Parser GqlValue
parseEnumValue = do
  name <- parseName
  pure (GqlEnumValue name)

parseName :: Parser String
parseName = do
  first <- satisfy isNameStart
  rest <- many (satisfy isNameChar)
  skipWhitespace
  pure (SCU.fromCharArray (Array.cons first rest))

isNameStart :: Char -> Boolean
isNameStart c =
  (c >= 'a' && c <= 'z')
    || (c >= 'A' && c <= 'Z')
    || c == '_'

isNameChar :: Char -> Boolean
isNameChar c = isNameStart c || isDigit c

isDigit :: Char -> Boolean
isDigit c = c >= '0' && c <= '9'
