module Kt2_a

import Data.IOArray
import Data.String
import Data.Vect


-- Ülesanne 1 (paberil)
-- Joonista järgmiste λ-termide tüübipuud, kasutades lihtsalt tüübitud λ-arvutuse reegleid (kui võimalik).

-- a) (λx:Int. λy:Int. add x (add y 3)) : Int -> Int -> Int
-- b) (λf:Int->Int. λx:Int. f (f x)) : (Int -> Int) -> Int -> Int


-- Ülesanne 2 (paberil)
-- Tõesta järgmine intuitionistlik loogika valem joonistades tõestuspuu:

-- ¬(A ∨ B) ⊃ ¬A 



-- Ülesanne 3

-- Kirjuta Idrises protseduur, mis loeb ridahaaval kasutaja sisestatud 
-- teksti ja väljastab selle tagurpidises järjestrusers, 
-- kui kasutaja sisestab tühja rea.

-- Main> :exec prod
-- aa
-- bb
-- cc

-- Tagurpidi tekst:
-- cc
-- bb
-- aa



prod : IO ()
prod = g []
  where 
    h : List String -> IO ()
    h [] = pure()
    h (x::xs) = do
      putStrLn x
      h xs
    g : List String -> IO ()
    g xs = do
      l <- getLine
      if l == "" then h xs else g (l::xs)

-- Ülesanne 4

f : Nat -> Nat
f 0 = 0
f (S k) = S (k*2)

sepBy : {n : Nat} -> Vect n a -> a -> Vect (f n) a
sepBy [] x = []
sepBy (y :: z ::  xs) x = y :: x :: sepBy (z :: xs) x
sepBy [x] _=  [x]

{-0 a : Type
   y : a
   xs : Vect len a
   x : a
 0 n : Nat
------------------------------
sepBy_rhs_3 : Vect (mult len 2) a
-}


-- Kirjuta funktsioon sepBy, mis võtab sisendiks vektori ja väärtuse 
-- ning eraldab selle vektori elemendid antud väärtusega.

-- Näiteks:
-- sepBy [1,2,3] 0 == [1,0,2,0,3]
-- sepBy ["a","b","c","d"] "-" == ["a", "-", "b", "-", "c", "-", "d"]
-- sepBy [] 42 == []sepBy [1,2,3] 0 == [1,0,2,0,3]


-- Ülesanne 5

-- Kirjuta funktsioonid addAt ja removeFrom, mis lisavad ja eemaldavad
-- vektorist elemendi antud indeksil.

addAt : (k : Nat) -> a -> Vect (k + n) a -> Vect (k + 1 + n) a
addAt 0 x xs = x :: xs
addAt (S k) x (y :: xs) = y :: addAt k x xs

removeFrom : (k:Nat) -> Vect (k+1+n) a -> Vect (k+n) a
removeFrom 0 (x :: xs) = xs
removeFrom (S k) (x :: xs) = x :: removeFrom k xs

-- Näiteks:
-- Main> addAt 4 'x' ['a', 'b', 'c', 'd', 'e']
-- ['a', 'b', 'c', 'd', 'x', 'e']
-- Main> addAt 0 'x' ['a', 'b', 'c', 'd', 'e']
-- ['x', 'a', 'b', 'c', 'd', 'e']    
-- Main> removeFrom 3  ['a', 'b', 'c', 'd', 'e']
-- ['a', 'b', 'c', 'e']
-- Main> removeFrom 1  ['a', 'b', 'c', 'd', 'e']
-- ['a', 'c', 'd', 'e']

-- Ülesanne 6

-- Vaadake etteantud koodi ja defineerige järgnevad 
-- lineaarsete tüüpidega funktsioonid.

-- etteantud kood:
add : (1 _ : Nat) -> (1 _: Nat) -> Nat
add x 0 = x
add 0 (S k) = S k
add (S j) (S k) = 2+j+k
 
mul : (1 _ : Nat) -> (1 _: Nat) -> Nat
mul 0 0 = 0
mul (S k) 0 = 0
mul 0 (S k) = 0
mul (S j) (S k) = (S j)*(S k)

namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a
 
-- a) seqL -- rakendab funktsioonid järjest
seqL : (1 _: Lin.List ((1 _ : a) -> a)) -> (1 _: a) -> a
seqL [] x = x
seqL (y :: z) x = seqL z (y x)
 
-- Näited:
-- Main> seqL [add 1, add 2] 0
-- 3
-- Main> seqL [add 3, mul 0, add 4] 0
-- 4
 
--  b) mapL -- foldr, kus akumulaator ja list on lineaarsed
foldLl : ((1 _ : a) -> (1 _ : b) -> a) -> (1 _ : Lin.List b) -> a -> a
foldLl f [] y = y
foldLl f (x::xs) y = f (foldLl f xs y) x
-- f x (foldLl f z y)

{-0 b : Type
 0 a : Type
 1 x : b
 1 z : List b
   y : a
   f : (1 _ : a) -> (1 _ : b) -> a
------------------------------
foldLl_rhs_1 : a-}

-- Näited:
-- Main> foldLl (\ x, y => mul x y) [2,0] 1
-- 0
-- Main> foldLl (\ x, y => mul x y) [2,5] 1
-- 10
