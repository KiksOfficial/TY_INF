module Suurkodutoo2

import Data.List
import Data.Maybe
import Data.String
import Data.String.Parser
import System
import System.File

%default covering

data Term = Var String | K String | Arv Integer | App Term Term | Lam String Term

konstandid : List String
konstandid = words "add sub mul iszero true false cond nil cons tl hd null Y"

nimi : Parser String
nimi = lexeme $ do
  s <- takeWhile1 (\c => isAlphaNum c && c /= 'λ')
  case unpack s of
    c :: _ => if isAlpha c then pure s else empty
    [] => empty

muutuja_nimi : Parser String
muutuja_nimi = do
  x <- nimi
  if elem x konstandid then empty else pure x

mutual
  term : Parser Term
  term = abstraktsioon <|> rakendus

  abstraktsioon : Parser Term
  abstraktsioon = do
    _ <- token "\\" <|> token "λ"
    xs <- some muutuja_nimi
    _ <- token "."
    keha <- term
    pure (foldr Lam keha xs)

  rakendus : Parser Term
  rakendus = do
    f <- aatom
    args <- many aatom
    pure (foldl App f args)

  aatom : Parser Term
  aatom = sulgudes <|> (Arv <$> lexeme integer) <|> nimeTerm
    where
      sulgudes : Parser Term
      sulgudes = do
        _ <- token "("
        t <- term
        _ <- token ")"
        pure t
      nimeTerm : Parser Term
      nimeTerm = do
        x <- nimi
        pure (if elem x konstandid then K x else Var x)

Defs : Type
Defs = List (String, Term)

definitsioon : Parser (String, Term)
definitsioon = do
  x <- muutuja_nimi
  _ <- token "="
  t <- term
  _ <- token ";"
  pure (x, t)

programm : Parser Defs
programm = do
  spaces
  ds <- some definitsioon
  eos
  pure ds

vabad : Term -> List String
vabad (Var x) = [x]
vabad (Lam x b) = filter (/= x) (vabad b)
vabad (App f a) = nub (vabad f ++ vabad a)
vabad _ = []

varske : String -> List String -> Nat -> String
varske algus kasutusel n =
  let nimi = algus ++ show n in
  if elem nimi kasutusel then varske algus kasutusel (S n) else nimi

-- Asendame korraga. Sideparameeter varjab samanimelise definitsiooni.
-- Kui keha sisse toodav vaba nimi kattub parameetriga, nimetame parameetri ümber.
asenda : Defs -> Term -> Term
asenda ds (Var x) = fromMaybe (Var x) (lookup x ds)
asenda ds (App f a) = App (asenda ds f) (asenda ds a)
asenda ds (Lam x b) =
  let fv = vabad b
      alles = filter (\p => fst p /= x && elem (fst p) fv) ds
      lisatud = concatMap (vabad . snd) alles in
  if elem x lisatud
     then let y = varske x (fv ++ lisatud ++ map fst ds) 1 in
          Lam y (asenda ((x, Var y) :: alles) b)
     else Lam x (asenda alles b)
asenda _ t = t

laienda : Defs -> List String -> String -> Either String Term
laienda ds tee x =
  if elem x tee then Left ("Vastastikune rekursioon: " ++ x)
  else case lookup x ds of
    Nothing => Left ("Definitsioon puudub: " ++ x)
    Just rhs => do
      let b = if elem x (vabad rhs) then App (K "Y") (Lam x rhs) else rhs
      let nimed = map fst ds
      let deps = filter (\k => elem k nimed) (vabad b)
      vaartused <- traverse (laienda ds (x :: tee)) deps
      pure (asenda (zip deps vaartused) b)

algterm : Defs -> Either String Term
algterm ds =
  let xs = map fst ds in
  if xs == nub xs then laienda ds [] "main" else Left "Korduv definitsioon."

-- Üks beeta- või delta-reduktsioon termi juures.
juur : Term -> Maybe Term
juur (App (Lam x b) a) = Just (asenda [(x, a)] b)
juur (App (K "Y") f) = Just (App f (App (K "Y") f))
juur (App (App (K "add") (Arv m)) (Arv n)) = Just (Arv (m+n))
juur (App (App (K "sub") (Arv m)) (Arv n)) = Just (Arv (m-n))
juur (App (App (K "mul") (Arv m)) (Arv n)) = Just (Arv (m*n))
juur (App (K "iszero") (Arv n)) = Just (K (if n == 0 then "true" else "false"))
juur (App (App (App (K "cond") (K "true")) a) _) = Just a
juur (App (App (App (K "cond") (K "false")) _) b) = Just b
juur (App (K "hd") (App (App (K "cons") h) _)) = Just h
juur (App (K "tl") (App (App (K "cons") _) t)) = Just t
juur (App (K "null") (K "nil")) = Just (K "true")
juur (App (K "null") (App (App (K "cons") _) _)) = Just (K "false")
juur _ = Nothing

data Jarjekord = Normaal | Aplikatiiv

mutual
  samm : Jarjekord -> Term -> Maybe Term
  samm Normaal t = case juur t of
    Just u => Just u
    Nothing => laps Normaal t
  samm Aplikatiiv t = case laps Aplikatiiv t of
    Just u => Just u
    Nothing => juur t

  laps : Jarjekord -> Term -> Maybe Term
  laps j (Lam x b) = Lam x <$> samm j b
  laps j (App f a) = case samm j f of
    Just g => Just (App g a)
    Nothing => App f <$> samm j a
  laps _ _ = Nothing

sulud : Bool -> String -> String
sulud True s = "(" ++ s ++ ")"
sulud False s = s

kuva : Nat -> Term -> String
kuva _ (Var x) = x
kuva _ (K k) = k
kuva _ (Arv n) = show n
kuva p (Lam x b) = sulud (p > 0) ("λ" ++ x ++ ". " ++ kuva 0 b)
kuva p (App f a) = sulud (p > 1) (kuva 1 f ++ " " ++ kuva 2 a)

Show Term where
  show = kuva 0

redutseeri : Jarjekord -> Bool -> Maybe Nat -> Nat -> Term -> IO ()
redutseeri j koik piir n t = do
  when koik (putStrLn (show n ++ "  " ++ show t))
  case samm j t of
    Nothing => unless koik (putStrLn (show t))
    Just u => if piir == Just n then die ("Sammupiir täitus: " ++ show n)
              else redutseeri j koik piir (S n) u

kasutus : String
kasutus = "lambda [normal|applicative] [steps] [limit N] fail.lam"

kaivita : Jarjekord -> Bool -> Maybe Nat -> List String -> IO ()
kaivita j k p ("normal" :: xs) = kaivita Normaal k p xs
kaivita j k p ("applicative" :: xs) = kaivita Aplikatiiv k p xs
kaivita j k p ("steps" :: xs) = kaivita j True p xs
kaivita j k p ("limit" :: s :: xs) =
  case parse (natural <* eos) s of
    Left _ => die kasutus
    Right (n, _) => kaivita j k (Just n) xs
kaivita j k p [path] = do
  Right src <- readFile path | Left err => die (show err)
  Right (ds, _) <- pure (parse programm src) | Left err => die err
  Right t <- pure (algterm ds) | Left err => die err
  redutseeri j k p 0 t
kaivita _ _ _ _ = die kasutus

loeFail : String -> IO ()
main : IO ()
main = do
  _ :: args <- getArgs | [] => die kasutus
  kaivita Normaal False Nothing args
