module Kt2_test7

import Data.Vect
import Data.Nat

-- =========================================================================
-- Ülesanne 1 (IO ja tingimuslik kordus)
-- =========================================================================
-- Kirjuta Idrises protseduur `guessGame`, mis võtab argumendiks salajase 
-- täisarvu `secret : Int` ja küsib kasutajalt arve senikaua, kuni kasutaja
-- sisestab õige arvu.
-- * Kui pakkumine on väiksem kui `secret`, väljasta "Liiga vaike!"
-- * Kui pakkumine on suurem kui `secret`, väljasta "Liiga suur!"
-- * Kui pakkumine on õige, väljasta "Oige! Katseid: <n>" ja lõpeta.

-- Näide:
-- Main> :exec guessGame 42
-- 10
-- Liiga vaike!
-- 50
-- Liiga suur!
-- 42
-- Oige! Katseid: 3

guess_main : Int -> Int -> IO ()
guess_main katse secret = do
  sisend <- getLine
  let guess : Int = cast sisend
  if guess == secret
    then putStrLn ("Oige! Katseid: " ++ show (1 + katse))
    else if guess < secret
      then do
        putStrLn "Liiga vaike!"
        guess_main (katse + 1) secret
      else do
        putStrLn "Liiga suur!"
        guess_main (katse + 1) secret

guessGame : Int -> IO ()
guessGame secret = guess_main 0 secret

-- =========================================================================
-- Ülesanne 2 (Vektori elementide eemaldamine / pikkuse arvutus)
-- =========================================================================
-- Kirjuta abifunktsioon `halfCeil : Nat -> Nat` ja funktsioon `everySecond`,
-- mis jätab vektorisse alles elemendid paaritutel positsioonidel (1., 3., 5. jne,
-- ehk indeksitel 0, 2, 4...).

halfCeil : Nat -> Nat
halfCeil 0 = 0
halfCeil 1 = 1
halfCeil (S (S k)) = S (halfCeil k)

everySecond : Vect n a -> Vect (halfCeil n) a
everySecond [] = []
everySecond (x :: y :: xs) = x  :: (everySecond xs)
everySecond [x] = [x]

-- Näited:
-- everySecond ['a', 'b', 'c', 'd', 'e'] == ['a', 'c', 'e']
-- everySecond [10, 20, 30, 40] == [10, 30]
-- everySecond [99] == [99]
-- everySecond [] == []


-- =========================================================================
-- Ülesanne 3 (Indekseeritud vektorid: splitAt)
-- =========================================================================
-- Kirjuta funktsioon `splitVect`, mis tükeldab `(k + n)`-elemendilise vektori
-- kaheks vektoriks pikkustega `k` ja `n`.

splitVect : (k : Nat) -> Vect (k + n) a -> (Vect k a, Vect n a)
splitVect 0 xs = ([], xs)
splitVect (S k) (x :: xs) =
  let (left, right) = splitVect k xs
  in (x :: left, right)

-- Näited:
-- splitVect 2 ['a', 'b', 'c', 'd', 'e'] == (['a', 'b'], ['c', 'd', 'e'])
-- splitVect 0 [1, 2, 3] == ([], [1, 2, 3])
-- splitVect 3 [1, 2, 3] == ([1, 2, 3], [])


-- =========================================================================
-- Ülesanne 4 (Lineaarsed tüübid / QTT)
-- =========================================================================
-- Vaata etteantud lineaarse listi ja lineaarse kahendpuu definitsioone
-- ning kirjuta nõutud funktsioonid.

namespace Lin
  public export
  data List : Type -> Type where
    Nil  : Lin.List a
    (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

  public export
  data Tree : Type -> Type where
    Leaf : (1 _ : a) -> Lin.Tree a
    Node : (1 _ : Lin.Tree a) -> (1 _ : Lin.Tree a) -> Lin.Tree a

-- a) `appendL` -- ühendab kaks lineaarset listi üheks lineaarseks listiks.

appendL : (1 _ : Lin.List a) -> (1 _ : Lin.List a) -> Lin.List a
appendL [] ys = ys
appendL (x :: y) ys = x :: appendL y ys

-- b) `flattenL` -- teisendab lineaarse kahendpuu lineaarseks listiks
-- (vasakult paremale), kasutades eelnevat `appendL` funktsiooni.

flattenL : (1 _ : Lin.Tree a) -> Lin.List a
flattenL (Leaf x) = [x]
flattenL (Node x y) = appendL (flattenL x) (flattenL y)

-- c) `mapMaybeL` -- rakendab lineaarset funktsiooni igale elemendile;
-- kui tulemus on `Just y`, lisab selle uude listi, kui `Nothing`, jätab vahele
-- (kuna `Nothing` ei sisalda lineaarset väärtust, on element juba ära tarbitud!).

mapMaybeL : ((1 _ : a) -> Maybe b) -> (1 _ : Lin.List a) -> Lin.List b
mapMaybeL f [] = []
mapMaybeL f (x :: xs) =
  case f x of
    Nothing  => mapMaybeL f xs
    Just val => val :: mapMaybeL f xs
