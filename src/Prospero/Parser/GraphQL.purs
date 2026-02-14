module Prospero.Parser.GraphQL
  ( parseDocument
  ) where

import Prelude

import Control.Alt ((<|>))
import Control.Lazy (defer)
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Newtype (wrap)
import Data.Tuple.Nested (type (/\), (/\))
import Prospero.Parser.AST (Argument, Definition(..), Directive, Document(..), FieldNode, Fragment, FragmentSpread, InlineFragment, ObjectField, OperationType(..), Selection(..), SelectionSet, TypeCondition, TypeRef(..), Value(..), VariableDef)
import Prospero.Parser.Monad (Parser, eof, expect, many, many1, optional, take, try)
import Prospero.Parser.Token (Name, Separated, SourceToken, Token(..), Wrapped)

parseDocument :: Parser Document
parseDocument = do
  defs <- many1 parseDefinition
  _ <- eof
  pure (Document defs)

parseDefinition :: Parser Definition
parseDefinition = defer \_ ->
  try parseFragmentDefinition <|> try parseOperationDefinition <|> parseShorthandDefinition

parseOperationDefinition :: Parser Definition
parseOperationDefinition = do
  opTok /\ opType <- parseOperationType
  name <- optional (try parseName)
  varDefs <- optional (try parseVariableDefinitions)
  directives <- parseDirectives
  selSet <- parseSelectionSet
  pure
    ( OperationDefinition
        { operationType: Just (opTok /\ opType)
        , name
        , variableDefinitions: varDefs
        , directives
        , selectionSet: selSet
        }
    )

parseShorthandDefinition :: Parser Definition
parseShorthandDefinition = do
  selSet <- parseSelectionSet
  pure
    ( OperationDefinition
        { operationType: Nothing
        , name: Nothing
        , variableDefinitions: Nothing
        , directives: []
        , selectionSet: selSet
        }
    )

parseFragmentDefinition :: Parser Definition
parseFragmentDefinition = do
  keyword <- expectName "fragment"
  name <- parseName
  tc <- parseTypeCondition
  directives <- parseDirectives
  selSet <- parseSelectionSet
  pure
    ( FragmentDefinition
        ({ keyword, name, typeCondition: tc, directives, selectionSet: selSet } :: Fragment)
    )

parseOperationType :: Parser (SourceToken /\ OperationType)
parseOperationType = take \tok -> case tok.value of
  TokName "query" -> Right (tok /\ Query)
  TokName "mutation" -> Right (tok /\ Mutation)
  TokName "subscription" -> Right (tok /\ Subscription)
  _ -> Left "Expected operation type (query, mutation, subscription)"

parseSelectionSet :: Parser SelectionSet
parseSelectionSet = defer \_ -> do
  open <- expect TokLeftBrace
  sels <- many1 parseSelection
  close <- expect TokRightBrace
  pure (wrap { open, value: sels, close })

parseSelection :: Parser Selection
parseSelection = defer \_ ->
  try parseFragmentSpreadSelection
    <|> try parseInlineFragmentSelection
    <|> parseFieldSelection

parseFieldSelection :: Parser Selection
parseFieldSelection = defer \_ -> do
  field <- parseFieldNode
  pure (SelectionField field)

parseFragmentSpreadSelection :: Parser Selection
parseFragmentSpreadSelection = defer \_ -> do
  spread <- parseFragmentSpread
  pure (SelectionFragmentSpread spread)

parseInlineFragmentSelection :: Parser Selection
parseInlineFragmentSelection = defer \_ -> do
  frag <- parseInlineFragment
  pure (SelectionInlineFragment frag)

parseFieldNode :: Parser FieldNode
parseFieldNode = defer \_ -> do
  nameOrAlias <- parseName
  alias <- optional (try (expect TokColon))
  case alias of
    Just colonTok -> do
      actualName <- parseName
      arguments <- optional (try parseArguments)
      directives <- parseDirectives
      selSet <- optional (try parseSelectionSet)
      pure { alias: Just (nameOrAlias /\ colonTok), name: actualName, arguments, directives, selectionSet: selSet }
    Nothing -> do
      arguments <- optional (try parseArguments)
      directives <- parseDirectives
      selSet <- optional (try parseSelectionSet)
      pure { alias: Nothing, name: nameOrAlias, arguments, directives, selectionSet: selSet }

parseFragmentSpread :: Parser FragmentSpread
parseFragmentSpread = do
  spread <- expect TokSpread
  name <- parseNameExcept "on"
  directives <- parseDirectives
  pure { spread, name, directives }

parseInlineFragment :: Parser InlineFragment
parseInlineFragment = defer \_ -> do
  spread <- expect TokSpread
  tc <- optional (try parseTypeCondition)
  directives <- parseDirectives
  selSet <- parseSelectionSet
  pure { spread, typeCondition: tc, directives, selectionSet: selSet }

parseArguments :: Parser (Wrapped (Separated Argument))
parseArguments = defer \_ -> do
  open <- expect TokLeftParen
  args <- parseSeparated parseArgument
  close <- expect TokRightParen
  pure (wrap { open, value: args, close })

parseArgument :: Parser Argument
parseArgument = defer \_ -> do
  name <- parseName
  colon <- expect TokColon
  value <- parseValue
  pure { name, colon, value }

parseValue :: Parser Value
parseValue = defer \_ ->
  parseVariableValue
    <|> parseIntValue
    <|> parseFloatValue
    <|> parseStringValue
    <|> parseBlockStringValue
    <|> parseBooleanValue
    <|> parseNullValue
    <|> parseListValue
    <|> parseObjectValue
    <|> parseEnumValue

parseVariableValue :: Parser Value
parseVariableValue = do
  dollar <- expect TokDollar
  name <- parseName
  pure (ValueVariable dollar name)

parseIntValue :: Parser Value
parseIntValue = take \tok -> case tok.value of
  TokInt i -> Right (ValueInt tok i)
  _ -> Left "Expected integer"

parseFloatValue :: Parser Value
parseFloatValue = take \tok -> case tok.value of
  TokFloat n -> Right (ValueFloat tok n)
  _ -> Left "Expected float"

parseStringValue :: Parser Value
parseStringValue = take \tok -> case tok.value of
  TokString s -> Right (ValueString tok s)
  _ -> Left "Expected string"

parseBlockStringValue :: Parser Value
parseBlockStringValue = take \tok -> case tok.value of
  TokBlockString s -> Right (ValueBlockString tok s)
  _ -> Left "Expected block string"

parseBooleanValue :: Parser Value
parseBooleanValue = take \tok -> case tok.value of
  TokName "true" -> Right (ValueBoolean tok true)
  TokName "false" -> Right (ValueBoolean tok false)
  _ -> Left "Expected boolean"

parseNullValue :: Parser Value
parseNullValue = take \tok -> case tok.value of
  TokName "null" -> Right (ValueNull tok)
  _ -> Left "Expected null"

parseEnumValue :: Parser Value
parseEnumValue = do
  name <- parseNameExcept "true"
  pure (ValueEnum name)

parseListValue :: Parser Value
parseListValue = defer \_ -> do
  open <- expect TokLeftBracket
  values <- many parseValue
  close <- expect TokRightBracket
  pure (ValueList (wrap { open, value: values, close }))

parseObjectValue :: Parser Value
parseObjectValue = defer \_ -> do
  open <- expect TokLeftBrace
  fields <- parseSeparated parseObjectField
  close <- expect TokRightBrace
  pure (ValueObject (wrap { open, value: fields, close }))

parseObjectField :: Parser ObjectField
parseObjectField = defer \_ -> do
  name <- parseName
  colon <- expect TokColon
  value <- parseValue
  pure { name, colon, value }

parseTypeCondition :: Parser TypeCondition
parseTypeCondition = do
  on <- expectName "on"
  name <- parseName
  pure { on, name }

parseVariableDefinitions :: Parser (Wrapped (Separated VariableDef))
parseVariableDefinitions = defer \_ -> do
  open <- expect TokLeftParen
  vars <- parseSeparated parseVariableDef
  close <- expect TokRightParen
  pure (wrap { open, value: vars, close })

parseVariableDef :: Parser VariableDef
parseVariableDef = defer \_ -> do
  dollar <- expect TokDollar
  name <- parseName
  colon <- expect TokColon
  ty <- parseTypeRef
  defaultVal <- optional do
    eq <- try (expect TokEquals)
    val <- parseValue
    pure (eq /\ val)
  directives <- parseDirectives
  pure { dollar, name, colon, "type": ty, defaultValue: defaultVal, directives }

parseTypeRef :: Parser TypeRef
parseTypeRef = defer \_ -> do
  base <- parseBaseTypeRef
  bang <- optional (try (expect TokBang))
  case bang of
    Just bangTok -> pure (TypeNonNull base bangTok)
    Nothing -> pure base

parseBaseTypeRef :: Parser TypeRef
parseBaseTypeRef = defer \_ ->
  parseListTypeRef <|> parseNamedTypeRef

parseNamedTypeRef :: Parser TypeRef
parseNamedTypeRef = do
  name <- parseName
  pure (TypeNamed name)

parseListTypeRef :: Parser TypeRef
parseListTypeRef = defer \_ -> do
  open <- expect TokLeftBracket
  inner <- parseTypeRef
  close <- expect TokRightBracket
  pure (TypeList (wrap { open, value: inner, close }))

parseDirectives :: Parser (Array Directive)
parseDirectives = many parseDirective

parseDirective :: Parser Directive
parseDirective = defer \_ -> do
  at <- expect TokAt
  name <- parseName
  arguments <- optional (try parseArguments)
  pure { at, name, arguments }

parseName :: Parser Name
parseName = take \tok -> case tok.value of
  TokName s -> Right (wrap { token: tok, name: s })
  _ -> Left "Expected name"

parseNameExcept :: String -> Parser Name
parseNameExcept excluded = take \tok -> case tok.value of
  TokName s | s /= excluded && s /= "true" && s /= "false" && s /= "null" -> Right (wrap { token: tok, name: s })
  _ -> Left ("Expected name (not '" <> excluded <> "')")

expectName :: String -> Parser SourceToken
expectName s = take \tok -> case tok.value of
  TokName n | n == s -> Right tok
  _ -> Left ("Expected '" <> s <> "'")

parseSeparated :: forall a. Parser a -> Parser (Separated a)
parseSeparated p = do
  hd <- p
  tl <- many do
    sep <- try (expect TokColon)
    item <- p
    pure (sep /\ item)
  pure (wrap { head: hd, tail: tl })
