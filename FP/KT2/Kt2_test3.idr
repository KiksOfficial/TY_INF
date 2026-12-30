module Kt2_test3

import Data.String
import Data.Vect

-- ============================================================================
-- Ülesanne 1 (paberil)
-- Joonista järgmiste λ-termide tüübipuud, kasutades lihtsalt tüübitud 
-- λ-arvutuse reegleid (kui võimalik). Kui term ei ole tüübitav, põhjenda miks.
-- ============================================================================

-- a) (λg:Bool->Int. λb:Bool. add (g b) (g False)) : (Bool -> Int) -> Bool -> Int
-- b) (λx:Int. λy:Int->Bool. if (y x) then y else (λz:Int. False)) : Int -> (Int -> Bool) -> (Int -> Bool)
-- c) (λf:Int->Int. f (λx:Int. x)) : (Int -> Int) -> Int


-- ============================================================================
-- Ülesanne 2 (paberil)
-- Tõesta järgmised intuitsionistliku loogika valemid, joonistades tõestuspuu:
-- ============================================================================

-- a) (A ⊃ B) ⊃ ((A ⊃ ¬B) ⊃ ¬A)
-- b) ¬A ⊃ ¬(A ∧ B)


-- ============================================================================
-- Ülesanne 3 (IO)
-- Kirjuta Idrises protseduur `loePaaris`, mis loeb ridahaaval kasutaja 
-- sisestatud täisarve (nt `cast` abil), kuni kasutaja sisestab rea "0".
-- Seejärel väljastab protseduur sisestatud PAARISARVUDE summa ja
-- kõige suurema sisestatud positiivse arvu (või 0, kui positiivseid polnud).
--
-- Näide:
-- Main> :exec loePaaris
-- 5
-- 4
-- 7
-- 2
-- 0
-- Paarisarvude summa: 6
-- Suurim arv: 7
-- ============================================================================

-- Kirjuta oma lahendus siia.
--

calc_suurim : Integer -> Integer -> Integer
calc_suurim sisend acc = if sisend > acc then sisend else acc

paaris_summa : Integer -> Integer -> Integer
paaris_summa sisend acc = if sisend /= 1 && sisend `mod` 2 == 0 then acc + sisend else acc

loePaaris : Integer -> Integer -> IO ()
loePaaris paaris_sum suurim = do
  sisend <- getLine
  if sisend == "0" then do
                   putStrLn ("Paaris summa: " ++ show (paaris_sum))
                   putStrLn ("Suurim arv: " ++ show (suurim))
    else loePaaris (paaris_summa (cast sisend) paaris_sum) (calc_suurim (cast sisend) suurim)

mainIO : IO ()
mainIO = loePaaris 0 0


-- ============================================================================
-- Ülesanne 4 (Vect ja pikkuse arvutamine)
-- Kirjuta funktsioon `sumPairs`, mis liidab kokku vektori kõrvuti asetsevad 
-- elemendid paarikaupa. Kui elemente on paaritu arv, jääb viimane element 
-- muutmata kujul alles. Määra ise sobiv pikkuse arvutamise abifunktsioon.
--
-- Näited:
-- sumPairs [1, 2, 3, 4] == [3, 7]
-- sumPairs [10, 20, 5] == [30, 5]
-- sumPairs [7] == [7]
-- sumPairs [] == []
-- ============================================================================

-- Kirjuta oma lahendus siia.
pairLen : Nat -> Nat
pairLen 0 = 0
pairLen 1 = 1
pairLen (S (S k)) = S (pairLen k)

calc_len : Nat -> Bool
calc_len n = if n == 1 then False else n `mod` 2 == 0

sumPairs : Num a => {n : Nat} -> Vect n a -> Vect (pairLen n) a
sumPairs [] = []
sumPairs [x] = [x]
sumPairs (y :: x :: xs) = y + x :: sumPairs xs


-- ============================================================================
-- Ülesanne 5 (Vect ja indeksid)
-- Kirjuta kaks funktsiooni:
-- 1) `swapAdjacent`, mis vahetab vektoris kohal `k` ja `k + 1` asuvad 
--    elemendid omavahel ära.
-- 2) `takeLast`, mis jätab vektorist alles ainult viimased `n` elementi 
--    (viskab eest `k` elementi ära, aga nii, et tagastustüüp on `Vect n a`).
--
-- Näited:
-- swapAdjacent 1 ['a', 'b', 'c', 'd'] == ['a', 'c', 'b', 'd']
-- swapAdjacent 0 [10, 20, 30] == [20, 10, 30]
-- takeLast 2 ['a', 'b', 'c', 'd', 'e'] == ['d', 'e']
-- ============================================================================

-- Kirjuta oma lahendus siia.
swapAdjacent : (k : Nat) -> Vect (k + 2 + n) a -> Vect (k + 2 + n) a
swapAdjacent 0 (x::y::xs)= y :: x ::  xs
swapAdjacent (S k) (x :: xs) = x :: swapAdjacent k xs

takeLast : {k : Nat} -> (n : Nat) -> Vect (k + n) a -> Vect n a
takeLast {k = 0} n xs = xs
takeLast {k = S m} n (_ :: xs) = takeLast {k = m} n xs


-- ============================================================================
-- Ülesanne 6 (Lineaarsed tüübid)
-- Kasuta allolevaid lineaarseid definitsioone:
-- ============================================================================

add : (1 _ : Nat) -> (1 _ : Nat) -> Nat
add x 0 = x
add 0 (S k) = S k
add (S j) (S k) = 2 + j + k

mul : (1 _ : Nat) -> (1 _ : Nat) -> Nat
mul 0 0 = 0
mul (S k) 0 = 0
mul 0 (S k) = 0
mul (S j) (S k) = (S j) * (S k)

namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

-- a) `zipWithL` -- võtab lineaarse kahe argumendiga funktsiooni ja kaks 
--    sama pikkusega (või lühema lõpuni käiva — NB! mõtle läbi, kuidas 
--    tüüp tagab, et ülejääke ei teki!) lineaarset listi ning ühendab 
--    need paarikaupa. Kasutame siin paaride listi `Lin.List (a, b)` või 
--    kahte listi eeldusel, et need on võrdse pikkusega — teeme puhtalt 
--    lineaarse `unconsL`, mis tükeldab mittetühja või suvalise lineaarse 
--    listi `Maybe (a, Lin.List a)` kujule!
--    NB: Defineeri vajadusel oma lineaarne paar `LPair`, sest tavaline `(a, b)`
--    ei pruugi lineaarseid komponente hoida!

-- b) `applyTwiceL` -- võtab lineaarse funktsiooni `f : (1 _ : a) -> a` 
--    (pane tähele: funktsioon ise EI ole lineaarne, vaid selle argument on!)
--    ja lineaarse väärtuse `x : a`, ning rakendab `f`-i väärtusele `x` 
--    kaks korda järjest (`f (f x)`).
--    Kirjuta ka sellele ise õigete kordsustega tüübisignatuur!
--
-- Näide:
-- Main> applyTwiceL (add 3) 4
-- 10
