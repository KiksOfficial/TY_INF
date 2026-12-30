module Kt2_test6

import Data.Vect
import Data.Nat

-- =========================================================================
-- Ülesanne 1 (IO ja oleku kogumine)
-- =========================================================================
-- Kirjuta Idrises protseduur `sumInput`, mis loeb ridahaaval kasutaja 
-- sisestatud täisarve (võid eeldada, et sisend on korrektne või kasutada 
-- `cast`), kuni kasutaja sisestab rea "0". Seejärel väljastab protseduur 
-- sisestatud arvude summa ja keskmise (täisarvuna, nt `div`).
-- (Kui kohe sisestatakse "0", väljasta "Summa: 0".)

-- Näide:
-- Main> :exec sumInput
-- 10
-- 20
-- 6
-- 0
-- Summa: 36
-- Keskmine: 12

give_avg_sum : Double -> Double -> IO ()
give_avg_sum acc count = do
  putStrLn ("Summa" ++ (show acc))
  let avg = acc / count
  putStrLn ("Keskmine" ++ (show avg))

mingi_func : Double ->  Double -> IO ()
mingi_func acc count = do

  sisend <- getLine
  if ( sisend) == "0" then give_avg_sum acc count else mingi_func (acc + (cast sisend)) (count + 1)

sumInput : IO ()
sumInput = mingi_func 0.0 0.0


-- =========================================================================
-- Ülesanne 2 (Vektorite pikkuse arvutus tüübitasemel)
-- =========================================================================
-- Kirjuta abifunktsioon `dupLen : Nat -> Nat` ning funktsioon `stutter`, 
-- mis dubleerib iga vektori elemendi.

dupLen : Nat -> Nat
dupLen 0 = 0
dupLen (S k) = S (S(dupLen k))

stutter : Vect n a -> Vect (dupLen n) a
stutter [] = []
stutter (x :: xs) = x :: x :: stutter xs

-- Näited:
-- stutter [1, 2, 3] == [1, 1, 2, 2, 3, 3]
-- stutter ["a", "b"] == ["a", "a", "b", "b"]
-- stutter [] == []


-- =========================================================================
-- Ülesanne 3 (Indekseeritud vektorid ja pikkuse tõestus/arvutus)
-- =========================================================================
-- Kirjuta funktsioon `replaceSlice`, mis asendab vektorist alates indeksist `k`
-- järgmised `m` elementi uue `m`-elemendilise vektoriga (kogupikkus ei muutu).
-- Pane tähele liitmise järjekorda tüübis!

replaceSlice : (k : Nat) -> Vect m a -> Vect (k + (m + n)) a -> Vect (k + (m + n)) a
replaceSlice k ys xs = ?replaceSlice_rhs

-- Näited:
-- replaceSlice 1 ['x', 'y'] ['a', 'b', 'c', 'd'] == ['a', 'x', 'y', 'd']
-- replaceSlice 0 [9, 8] [1, 2, 3] == [9, 8, 3]
-- replaceSlice 2 [] ['a', 'b', 'c'] == ['a', 'b', 'c']


-- =========================================================================
-- Ülesanne 4 (Lineaarsed tüübid / QTT)
-- =========================================================================
-- Vaata etteantud lineaarse listi definitsiooni ja kirjuta nõutud funktsioonid.
-- Jälgi, et lineaarseid ressursse (kogusega 1) ei dubleeritaks ega kaotataks!

namespace Lin
  public export
  data List : Type -> Type where
    Nil  : Lin.List a
    (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

-- a) `zipWithL` -- ühendab kaks sama pikkusega (või lühema järgi) lineaarset 
-- listi kasutades lineaarset funktsiooni. Kui üks list saab enne otsa,
-- tarbi ülejäänud elemendid etteantud `dropL` funktsiooniga.

dropL : ((1 _ : a) -> ()) -> (1 _ : Lin.List a) -> ()
dropL del [] = ()
dropL del (x :: xs) = let () = del x in dropL del xs

zipWithL : ((1 _ : a) -> (1 _ : b) -> c)
        -> ((1 _ : a) -> ())
        -> ((1 _ : b) -> ())
        -> (1 _ : Lin.List a)
        -> (1 _ : Lin.List b)
        -> Lin.List c
zipWithL f delA delB [] ys =
  let () = dropL delB ys in []
zipWithL f delA delB (x :: xs) [] =
  let () = delA x
      () = dropL delA xs
  in []
zipWithL f delA delB (x :: xs) (y :: ys) =
  f x y :: zipWithL f delA delB xs ys

-- b) `partitionL` -- jagab lineaarse listi kaheks vastavalt predikaadile,
-- mis tagastab väärtuse koos tõeväärtusega (et lineaarne element kaotsi ei läheks!).

partitionL : ((1 _ : a) -> (Bool, a))
          -> (1 _ : Lin.List a)
          -> (Lin.List a, Lin.List a)
partitionL p [] = ([], [])
partitionL p (x :: xs) =
  let (ok, x') = p x
      (ts, fs) = partitionL p xs
  in if ok
       then (x' :: ts, fs)
       else (ts, x' :: fs)
