module Kt_test2

import Data.String
import Data.Vect

-- ==========================================
-- Ülesanne 1 (paberil)
-- Joonista järgmiste λ-termide tüübipuud lihtsalt tüübitud λ-arvutuse reeglitega.
-- Eelda: add : Int -> Int -> Int, mul : Int -> Int -> Int, eq : Int -> Int -> Bool.
--
-- a) (λx:Int. λy:Int. add (mul x 2) y) : Int -> Int -> Int
-- b) (λg:Int -> Int -> Int. λx:Int. g x x) : (Int -> Int -> Int) -> Int -> Int


-- ==========================================
-- Ülesanne 2 (paberil)
-- Tõesta järgmine intuitionistliku loogika valem tõestuspuuga (looduslik tuletus):
--
-- (A ⊃ (B ⊃ C)) ⊃ ((A ⊃ B) ⊃ (A ⊃ C))


-- ==========================================
-- Ülesanne 3 (IO ja järjendid)
-- Kirjuta protseduur `kokkuvote`, mis loeb kasutajalt ridahaaval teksti,
-- kuni sisestatakse tühi rida "".
-- Seejärel väljastab programm:
--   1) rea "Kokku ridu: <N>" (kus N on sisestatud mittetühjade ridade arv),
--   2) seejärel kõik sisestatud read ALGSES järjekorras.
--
-- Näide:
-- Main> :exec kokkuvote
-- esimene
-- teine
-- kolmas
--
-- Kokku ridu: 3
-- esimene
-- teine
-- kolmas
--
prindi_list : List String -> IO ()
prindi_list [] = pure ()
prindi_list (x::xs) = do
  putStrLn x
  prindi_list xs

kokku_arvuta : Nat -> List String -> IO ()
kokku_arvuta i strs = do
  sisend <- getLine
  if sisend == "" then do
                  putStrLn (show i)
                  (prindi_list strs)
    else  kokku_arvuta (S i) (strs ++ [sisend])

kokkuvote : IO ()
kokkuvote = kokku_arvuta 0 []


-- ==========================================
-- Ülesanne 4 (Vect ja sõltuv tüüp)
-- Kirjuta funktsioon `paarisEemalda`, mis eemaldab vektorist iga teise
-- (indeksitel 1, 3, 5, ...) elemendi ja jätab alles indeksitel 0, 2, 4, ... olevad.
--
-- Vihje: mõtle läbi, kuidas pikkus `Nat` sõltub sisendvektori pikkusest `n`!
--
-- Näide:
-- paarisEemalda ['a', 'b', 'c', 'd', 'e'] == ['a', 'c', 'e']
-- paarisEemalda [10, 20]               == [10]
-- paarisEemalda {a = Int} []            == []

pikkusPaaris : Nat -> Nat
pikkusPaaris 0 = 0
pikkusPaaris 1 = 1
pikkusPaaris (S (S k)) = S (pikkusPaaris k)

paarisEemalda : Vect n a -> Vect (pikkusPaaris n) a
paarisEemalda [] = []
paarisEemalda (x :: y :: xs) = x :: paarisEemalda xs
paarisEemalda [x] = [x]


-- ==========================================
-- Ülesanne 5 (indeksiga lisamine/asendamine Vect-is)
-- Kirjuta funktsioon `asendaKohal`, mis asendab vektoris elemendi antud
-- indeksil `k` uue väärtusega `v`.
--
-- Näide:
-- asendaKohal 0 99 [1, 2, 3]         == [99, 2, 3]
-- asendaKohal 2 'Z' ['a','b','c','d'] == ['a','b','Z','d']

asendaKohal : (k : Nat) -> a -> Vect (k + 1 + n) a -> Vect (k + 1 + n) a
asendaKohal 0 x (y :: xs) = x :: xs
asendaKohal (S k) x (y :: xs) = y :: (asendaKohal k x xs)


-- ==========================================
-- Ülesanne 6 (Lineaarsed tüübid)
-- Kasuta etteantud `Lin.List` tüüpi ning funktsioone `incL` ja `doubleL`.

incL : (1 _ : Nat) -> Nat
incL 0 = 1
incL (S k) = S (S k)

doubleL : (1 _ : Nat) -> Nat
doubleL 0 = 0
doubleL (S k) = S (S (doubleL k))

namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

-- a) Kirjuta `rakendaKoigile`, mis rakendab iga listis olevat lineaarset
--    funktsiooni `Nat -> Nat` antud lineaarsele algväärtusele `Nat` vasakult paremale.
--    Näide: rakendaKoigile [incL, doubleL] 3 == 8  (sest doubleL (incL 3) = doubleL 4 = 8)
rakendaKoigile : (1 _ : Lin.List ((1 _ : Nat) -> Nat)) -> (1 _ : Nat) -> Nat
rakendaKoigile (f::fs) k = rakendaKoigile fs (f k)
rakendaKoigile [] k = k

-- b) Kirjuta `liidaLineaarne`, mis liidab kokku kõik elemendid lineaarses
--    `Lin.List Nat` listis (lineaarse akuga).
--    Näide: liidaLineaarne [1, 2, 3] == 6
liidaLineaarne : (1 _ : Lin.List Nat) -> Nat
liidaLineaarne xs = go 0 xs
  where
    go : Nat -> (1 _ : Lin.List Nat) -> Nat
    go summa [] = summa
    go summa (0 :: xs) = go summa xs
    go summa (S k :: xs) = go (summa + S k) xs
