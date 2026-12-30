import Data.String 
import Text.PrettyPrint.Prettyprinter
import Text.PrettyPrint.Prettyprinter.Render.String as Plain
import Text.PrettyPrint.Prettyprinter.Render.Terminal as Terminal

import Data.String.Parser   -- vajab '-p contrib'


-- Pa : Type -> Type
-- Pa x = String -> Either String (x, String)

-- string' : String -> Pa String
-- string' xs inp =
--     if isPrefixOf xs inp then 
--         Right (xs, strSubstr (strLength xs) (strLength inp) inp) 
--     else 
--         Left "Viga"


-- integer' : Pa Integer
-- integer' inp =
--     let (s,rest) = span isDigit inp in
--     if length s > 0 then
--         Right (cast s, rest)
--     else 
--         Left "Viga"

-- spaces' : Pa ()
-- spaces' inp =
--     let (a,r) = span isSpace inp in
--     Right ((), r)

-- takeWhile1' : (Char -> Bool) -> Pa String
-- takeWhile1' p inp =
--     let (a,r) = span p inp in
--     if length a > 0 then 
--         Right (a, r)
--     else
--         Left "Viga"

-- --  vaja, et defineerida liidesed:
-- --  Functor, Applicative, Alternative, Monad

-- pa_map : (a -> b) -> Pa a -> Pa b
-- pa_map f p inp = 
--     case p inp of 
--         (Left x) => Left x
--         (Right (x, y)) => Right (f x, y)

-- pure' : a -> Pa a
-- pure' x inp = Right (x, inp)

-- app' : Pa (a -> b) -> Pa a -> Pa b
-- app' f x inp =
--     case f inp of 
--         (Left y) => Left y
--         (Right (y, z)) => 
--             case x z of 
--                 (Left w) => Left w
--                 (Right (w, v)) => Right (y w, v)

-- empty' : Pa a
-- empty' inp = Left "Viga"

-- or' : Pa a -> Pa a -> Pa a
-- or' p1 p2 inp =
--     case p1 inp of
--         (Left x) => p2 inp
--         (Right x) => Right x

-- bind' : Pa a -> (a -> Pa b) -> Pa b
-- bind' x f inp =
--     case x inp of 
--         (Left y) => Left y
--         (Right (y,w)) => f y w

-- data Parser x =  MkParser (Pa x) 

-- unParser : Parser a -> Pa a
-- unParser (MkParser f) = f

-- string : String -> Parser String
-- string xs = MkParser (string' xs)

-- integer : Parser Integer
-- integer = MkParser integer'

-- spaces : Parser ()
-- spaces = MkParser spaces'

-- takeWhile1 : (Char -> Bool) -> Parser String
-- takeWhile1 p = MkParser (takeWhile1' p)

-- Functor Parser where
--     map f (MkParser p) = MkParser $ pa_map f p 

-- Applicative Parser where
--     pure x  = MkParser $ pure' x

--     (MkParser f) <*> (MkParser x) = MkParser $ app' f x 

-- Alternative Parser where
--     empty = MkParser $ empty'

--     (MkParser p1) <|> (MkParser p2) = MkParser $ or' p1 p2

-- Monad Parser where
--     (MkParser x) >>= f = MkParser $ bind' x (unParser . f)


arv : Parser Integer
arv = integer

yhik : Parser String
yhik = string "m"

-- parse arv "10 m"
-- parse arv "m/s"


yhik2 : Parser String
yhik2 = string "m" <|> string "km"

-- parse yhik2 "km/s"

pikkus : Parser (Integer, String)
pikkus = do
    n <- arv
    _ <- spaces
    u <- yhik2
    pure (n, u)

-- parse pikkus "10 km"


pikkus_m : Parser Integer
pikkus_m = do
    n <- arv
    _ <- string " "
    u <- yhik2
    pure (if u=="km" then 1000*n else n)


yhik_f : Parser (Integer -> Integer)
yhik_f = 
        (string "m"  <&> \ _ => id)
    <|> (string "km" <&> \ _ => (*1000))


export infixl 3 <**>
(<**>) : Parser a -> Parser (a -> b) -> Parser b
px <**> pf = do
    x <- px 
    f <- pf 
    pure (f x)

pikkus_m' : Parser Integer
pikkus_m' = (arv <* spaces) <**> yhik_f



-- <exp> ::= <integer>
--         | <variable>
--         | ( <exp> )
--         | <exp> + <exp>
--         | <exp> * <exp>

-- n: 2+3*4, 2*3+4,(x+y)*6

data Exp = I Integer | V String | P Exp Exp | M Exp Exp


ident : Parser String
ident = takeWhile1 isAlphaNum


exp_ver1 : Parser Exp
exp_ver1 = 
        (string "(" *> exp_ver1 <* string ")")
    <|> do  x <- exp_ver1 
            _ <- string "+"
            y <- exp_ver1 
            pure (P x y)
    <|> do  x <- exp_ver1 
            _ <- string "*"
            y <- exp_ver1 
            pure (M x y)
    <|> (integer <&> I)
    <|> (ident   <&> V)


-- <exp1> ::= <exp2> + <exp1>
--          | <exp2>

-- <exp2> ::= <exp3> * <exp2>
--          | <exp3> 

-- <exp3> ::= <integer>
--          | <variable> 
--          | ( <exp1> )

exp_ver2 : Parser Exp
exp_ver2 = exp1 
    where 
      mutual
        exp1 : Parser Exp
        exp1 =     do x <- exp2 
                      _ <- string "+"
                      y <- exp1 
                      pure (P x y)
               <|> exp2
        exp2 : Parser Exp
        exp2 =     do x <- exp3 
                      _ <- string "*"
                      y <- exp2 
                      pure (M x y)
               <|> exp3
        exp3 : Parser Exp
        exp3 =      (integer <&> I)
                <|> (ident   <&> V)
                <|> (string "(" *> exp1 <* string ")")

-- parse exp_ver2 "2*(1+3)"


data Json = 
        Null
    |   T String
    |   D Double
    |   B Bool
    |   A (List Json)
    |   O (List (String, Json))



mutual 
    sh : Json -> String
    sh Null = "null"
    sh (T str) = show str
    sh (D dbl) = show dbl
    sh (B x)   = show x
    sh (A xs)  = "["++ joinBy ", " (shs xs) ++ "]"
    sh (O xs)  = "{"++ joinBy ", " (sha xs) ++ "}"


    shs : List Json -> List String
    shs [] = [] 
    shs (x :: xs) = sh x :: shs xs

    sha : List (String, Json) -> List String
    sha [] = [] 
    sha ((x,y) :: xs) = (show x++": " ++sh y) :: sha xs

Show Json where
    show x = sh x


exampleUser : Json
exampleUser = O
  [ ("userId", D 1042)
  , ("username", T "alex_dev")
  , ("isActive", B True)
  , ("balance", D 250.75)
  , ("roles", A [T "admin", T "editor", T "viewer"])
  , ("profile", O
      [ ("firstName", T "Alex")
      , ("lastName", T "Rivera")
      , ("email", T "alex.rivera@example.com")
      , ("preferences", O
          [ ("theme", T "dark")
          , ("notifications", O
              [ ("email", B True)
              , ("sms", B False)
              ])
          ])
      ])
  , ("recentLogins", A
      [ O
          [ ("date", T "2026-11-28T09:15:00Z")
          , ("ip", T "192.168.1.10")
          ]
      , O
          [ ("date", T "2026-11-30T14:22:10Z")
          , ("ip", T "10.0.0.45")
          ]
      ])
  , ("deletedAt", Null)
  ]

-- :exec printLn exampleUser


prettyJoinBy : Doc () -> List (Doc ()) -> Doc ()
prettyJoinBy d [] = emptyDoc
prettyJoinBy d (x :: []) = x
prettyJoinBy d (x :: xs) = x <+> d <+> prettyJoinBy d xs

-- (peale loengut) parandatud variant
mutual 
    pr : Json -> Doc ()
    pr Null    = "null"
    pr (T str) = fromString (show str)
    pr (D dbl) = fromString (show dbl)
    pr (B x)   = fromString (show x)
    pr (A xs)  = 
        let content = prettyJoinBy ("," <++> line) (prs xs) in
        "[" <+> nest 2 (group (line <+> content)) <++> "]"
    pr (O xs)  = 
        let content = prettyJoinBy ("," <++> line) (pra xs) in 
        "{" <+> nest 2 (group (line <+> content))  <++> "}"

    prs : List Json -> List (Doc ())
    prs [] = [] 
    prs (x :: xs) = pr x :: prs xs

    pra : List (String, Json) -> List (Doc ())
    pra [] = [] 
    pra ((x,y) :: xs) = group (fromString (show x) <++> fromString ":" <++> group (pr y)) :: pra xs


renderAtWidth : Nat -> Doc ann -> String
renderAtWidth width doc =
  let opts = { layoutPageWidth := AvailablePerLine (cast width) 1.0 } defaultLayoutOptions
  in Plain.renderString (layoutPretty opts doc)

-- renderAtWidth 80 (pr exampleUser)

-- ð‘‘ âˆˆ D ::= text ð‘      -- text
--         | nl         -- newline
--         | ð‘‘ <> ð‘‘     -- unaligned concatenation
--         | nest ð‘› ð‘‘   -- increase the indentation level by ð‘›
--         | group ð‘‘ a  -- choice between flattening or not flattening


-- :exec putStrLn $ renderAtWidth 80 (pr exampleUser)


-- Annotations describe tokens, independently of how we render them.
-- The plain String renderer ignores these; the terminal renderer adds colors.
data JsonToken = JsonKey | JsonString | JsonNumber | JsonLiteral | JsonPunctuation

jsonPunctuation : String -> Doc JsonToken
jsonPunctuation = annotate JsonPunctuation . fromString

-- Idris's `show` uses Idris string escapes (e.g. numeric Unicode escapes).
-- JSON needs its own quoting; printable Unicode can be kept as-is.
jsonQuoted : String -> String
jsonQuoted str = "\"" ++ concatMap escape (unpack str) ++ "\""
  where
    hexDigit : Int -> Char
    hexDigit n = if n < 10 then chr (ord '0' + n) else chr (ord 'a' + n - 10)

    escape : Char -> String
    escape '"'  = "\\\""
    escape '\\' = "\\\\"
    escape '\b' = "\\b"
    escape '\f' = "\\f"
    escape '\n' = "\\n"
    escape '\r' = "\\r"
    escape '\t' = "\\t"
    escape c = if ord c < 32
                  then "\\u00" ++ pack [hexDigit (ord c `div` 16),
                                         hexDigit (ord c `mod` 16)]
                  else singleton c

-- The opening newline belongs INSIDE nest, so the first entry is indented too.
-- The closing newline belongs outside it, so the closing delimiter lines up.
-- group tries the complete container on one line before choosing this block.
jsonBlock : String -> String -> Doc JsonToken -> Doc JsonToken
jsonBlock opening closing body = group $
    jsonPunctuation opening <+> nest 2 (line' <+> body)
                            <+> line' <+> jsonPunctuation closing

jsonContainer : Json -> Bool
jsonContainer (A (_ :: _)) = True
jsonContainer (O (_ :: _)) = True
jsonContainer _ = False

mutual
    prFancy : Json -> Doc JsonToken
    prFancy Null = annotate JsonLiteral "null"
    prFancy (T str) = annotate JsonString (fromString (jsonQuoted str))
    prFancy (D dbl) = annotate JsonNumber (fromString (show dbl))
    prFancy (B b) = annotate JsonLiteral (if b then "true" else "false")
    prFancy (A []) = jsonPunctuation "[]"
    prFancy (O []) = jsonPunctuation "{}"
    prFancy (A xs) =
        let items = punctuate (jsonPunctuation ",") (prFancyValues xs)
        -- Scalar arrays pack as many entries as fit; arrays containing
        -- containers use one entry per line when the outer group breaks.
        in jsonBlock "[" "]" $
             if any jsonContainer xs then vsep items else fillSep items
    prFancy (O fields) =
        -- These callbacks run during layout: the very same Doc adapts to
        -- its starting column and the page width supplied by the renderer.
        column $ \start => pageWidth $ \page =>
          let longest = foldr (\(key, _), n => max n (cast (length (jsonQuoted key)))) (the Int 0) fields
              -- Cap alignment at a third of the available space. One long
              -- key should not force every other value far to the right.
              keyWidth = case page of
                  Unbounded => longest
                  AvailablePerLine columns _ =>
                      min longest (max 0 ((columns - start - 4) `div` 3))
          in jsonBlock "{" "}" $
               vsep (punctuate (jsonPunctuation ",") (prFancyFields keyWidth fields))

    prFancyValues : List Json -> List (Doc JsonToken)
    prFancyValues [] = []
    prFancyValues (x :: xs) = prFancy x :: prFancyValues xs

    prFancyFields : Int -> List (String, Json) -> List (Doc JsonToken)
    prFancyFields _ [] = []
    prFancyFields keyWidth ((key, value) :: fields) =
        let keyDoc = annotate JsonKey (fromString (jsonQuoted key))
            -- flatAlt takes BROKEN first, FLAT second. Only the broken
            -- object pads keys with fill; its inline version stays compact.
            label = flatAlt (fill keyWidth keyDoc) keyDoc <+> jsonPunctuation ":"
            field = if jsonContainer value
                        then label <++> prFancy value
                        -- hang is relative to the current column. A scalar
                        -- that will not fit after its key moves two columns in.
                        else hang 2 (label <+> softline <+> prFancy value)
        in field :: prFancyFields keyWidth fields

jsonTokenStyle : JsonToken -> AnsiStyle
jsonTokenStyle JsonKey = bold <+> color Cyan
jsonTokenStyle JsonString = color Green
jsonTokenStyle JsonNumber = color Yellow
jsonTokenStyle JsonLiteral = italic <+> color Magenta
jsonTokenStyle JsonPunctuation = color BrightBlack

-- layoutSmart looks ahead through nested blocks when deciding what fits.
-- Annotations have no width; choosing plain text or ANSI later keeps the layout.
layoutFancyAtWidth : Nat -> Json -> SimpleDocStream JsonToken
layoutFancyAtWidth width value =
    let opts = { layoutPageWidth := AvailablePerLine (cast width) 1.0 } defaultLayoutOptions
    in layoutSmart opts (prFancy value)

renderFancyAtWidth : Nat -> Json -> String
renderFancyAtWidth width = Plain.renderString . layoutFancyAtWidth width

putFancyAtWidth : Nat -> Json -> IO ()
putFancyAtWidth width = Terminal.renderIO . reAnnotateS jsonTokenStyle . layoutFancyAtWidth width

-- Plain text (the existing renderAtWidth also accepts prFancy's annotations):
-- :exec putStrLn $ renderFancyAtWidth 80 exampleUser
-- :exec putStrLn $ renderFancyAtWidth 40 exampleUser
-- :exec putStrLn $ renderAtWidth 80 (prFancy exampleUser)
-- Syntax-highlighted terminal output, with exactly the same layout:
-- :exec putFancyAtWidth 80 exampleUser


gen : Int -> Json
gen x = 
    if x > 1 then
        O [("1",gen (x-1)),("2",gen (x-2)),("3",gen (x-3)),("4", A [T "A", T "B", T "C"])]
    else 
        D 5.5 

