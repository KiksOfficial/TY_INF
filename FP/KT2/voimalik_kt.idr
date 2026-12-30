module KT2Variandid

import Data.Vect

-- KT 2 harjutusvariandid
-- Laadi fail käsuga idris2 KT2Variandid.idr.
-- IO ülesandeid proovi REPL-is käskudega :exec prod ja :exec countLines.

-- Mõlemas variandis kasutatav lineaarne list ja näitefunktsioonid.

namespace Lin
  public export
  data List : Type -> Type where
    Nil  : Lin.List a
    (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

add : (1 _ : Nat) -> (1 _ : Nat) -> Nat
add x 0 = x
add 0 (S k) = S k
add (S j) (S k) = 2 + j + k

mul : (1 _ : Nat) -> (1 _ : Nat) -> Nat
mul 0 0 = 0
mul (S k) 0 = 0
mul 0 (S k) = 0
mul (S j) (S k) = (S j) * (S k)


-- Variant A

-- Ülesanne 3. Loe tühja reani ning väljasta read tagurpidises järjekorras.
prod : IO ()
prod = go []
  where
    go : List String -> IO ()
    go acc = do
      line <- getLine
      if line == ""
        then do
          putStrLn "Tagurpidi tekst:"
          traverse_ putStrLn acc
        else go (line :: acc)

-- Ülesanne 4. Lisa eraldaja vektori elementide vahele.
f : Nat -> Nat
f 0 = 0
f (S k) = S (k * 2)

sepBy : Vect n a -> a -> Vect (f n) a
sepBy [] sep = []
sepBy [x] sep = [x]
sepBy (x :: y :: xs) sep = x :: sep :: sepBy (y :: xs) sep

-- Ülesanne 5. Lisa või eemalda element indeksil k.
-- Indeksid algavad nullist.
addAt : (k : Nat) -> a -> Vect (k + n) a -> Vect (k + 1 + n) a
addAt 0 x xs = x :: xs
addAt (S k) x (y :: ys) = y :: addAt k x ys

removeFrom : (k : Nat) -> Vect (k + 1 + n) a -> Vect (k + n) a
removeFrom 0 (x :: xs) = xs
removeFrom (S k) (x :: xs) = x :: removeFrom k xs

-- Ülesanne 6a. Rakenda funktsioonid listi järjekorras.
-- seqL [add 3, mul 0, add 4] 0 annab 4.
seqL : (1 fs : Lin.List ((1 _ : a) -> a)) -> (1 x : a) -> a
seqL [] x = x
seqL (f :: fs) x = seqL fs (f x)

-- Ülesanne 6b. Parempoolne fold, kus f saab akumulaatori esimesena.
-- foldLl mul [2, 5] 1 annab 10.
foldLl : ((1 _ : a) -> (1 _ : b) -> a) ->
         (1 xs : Lin.List b) -> a -> a
foldLl f [] acc = acc
foldLl f (x :: xs) acc = f (foldLl f xs acc) x


-- Variant B

-- Ülesanne 3. Loe tühja reani ning väljasta mittetühjade ridade arv.
countLines : IO ()
countLines = go 0
  where
    go : Nat -> IO ()
    go count = do
      line <- getLine
      if line == ""
        then printLn count
        else go (S count)

-- Ülesanne 4. Korda iga vektori elementi kaks korda.
dupEach : Vect n a -> Vect (n * 2) a
dupEach [] = []
dupEach (x :: xs) = x :: x :: dupEach xs

-- Ülesanne 5. Asenda element indeksil k.
-- REPL-is saab kasutada nime KT2Variandid.replaceAt.
replaceAt : (k : Nat) -> a -> Vect (k + 1 + n) a -> Vect (k + 1 + n) a
replaceAt 0 x (y :: ys) = x :: ys
replaceAt (S k) x (y :: ys) = y :: KT2Variandid.replaceAt k x ys

-- Ülesanne 6. Vasakpoolne fold lineaarse akumulaatoriga.
foldLeftL : ((1 _ : a) -> (1 _ : b) -> a) ->
            (1 xs : Lin.List b) -> (1 acc : a) -> a
foldLeftL f [] acc = acc
foldLeftL f (x :: xs) acc = foldLeftL f xs (f acc x)



















import Data.IOArray
import Data.String
import Data.Vect


-- Ülesanne 1

-- Kirjuta funktsioonid addAt ja removeFrom, mis lisavad ja eemaldavad
-- vektorist elemendi antud indeksil.

addAt : (k:Nat) -> a -> Vect (k+n) a -> Vect (k+1+n) a
addAt 0 x [] = [x]
addAt 0 x (y :: xs) = x :: (y :: xs)
addAt (S k) x (y :: xs) = y :: (addAt k x xs)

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

-- Ülesanne 2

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
foldLl f (x :: z) y = f (foldLl f z y) x

-- Näited:
-- Main> foldLl (\ x, y => mul x y) [2,0] 1
-- 0
-- Main> foldLl (\ x, y => mul x y) [2,5] 1
-- 10
--


