# Лабораторная работа 3.


ФИО: Торениязов Арман Ажинияз Улы 

Цель: получить навыки работы с вводом/выводом, потоковой обработкой данных, командной строкой.

## Реализация
```
linInter :: (Fractional a, Ord a, Show a) => [Point a] -> [a] -> [a]
linInter p l = fst $ help (const 0) p l
  where
    help :: (Fractional a, Ord a, Show a) => Func a -> [Point a] -> [a] -> ([a], Func a)
    help f points list = case points of
      [] -> (map f list, f)
      [(x1, y1)] ->
        let newF x = if f x1 /= y1 then y1 else f x in (map newF list, newF)
      ((x1, y1) : (x2, y2) : _) -> case list of
        [] -> ([], f)
        (cur : gen)
          | cur < x1 ->
              let newF = if f x1 /= y1 then linearF else f
                  (rest, finalF) = help newF points gen
               in (newF cur : rest, finalF)
          | cur >= x1 && cur <= x2 ->
              let newF x
                    | x >= x1 = linearF x
                    | otherwise = f x
                  (rest, finalF) = help newF points gen
               in (newF cur : rest, finalF)
          | cur > x2 ->
              let (rest, finalF) = help f (tail points) gen
               in (f cur : rest, finalF)
        where
          linearF x = k * x + b
          k = (y1 - y2) / (x1 - x2)
          b = y1 - k * x1
```
## Результаты
### stacktest
```
Cheking lagrangia interpolation
+++ OK, passed 1000 tests.
Cheking linear interpolation
+++ OK, passed 1000 tests.
```
### stackrun
```
0 1 5 0 0
1 2
3 0
(0.0,3.0)
(1.0,2.0)
(2.0,1.0)
(3.0,0.0)
4 10
(4.0,10.0)
<ctrll+C>
(5.0,20.0)
```
# Вывод
В ходе выполнения второй лабораторной работы были реализованы два метода интерполяции - линейная и лагранжева - с поддержкой потокового ввода данных и управления параметрами через командную строку. Программа умеет как печатать результаты в стандартный вывод, так и визуализировать полученную аппроксимацию при помощи `gnuplot`, что позволило на практике поработать с вводом/выводом и обработкой данных в потоке. Корректность реализации была проверена с использованием property-based тестирования (QuickCheck), где интерполяция сверялась с исходными опорными точками. В результате работа показала, как на Haskell можно сочетать численные методы, чистые функции и удобные средства взаимодействия с внешней средой.