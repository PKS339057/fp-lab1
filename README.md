# Лабораторная работа №1. Haskell: задачи Project Euler 6 и 15

- Студент: Пряничников Кирилл Сергеевич
- Группа: P3420
- ИСУ: 339057
- Язык: Haskell (GHC 9.14.1, GHC2024), для сравнения — Python

## Файлы проекта

- `src/Euler/Problem06.hs` и `src/Euler/Problem15.hs` содержат функции решений и списки именованных вариантов `variants`.
- `app/Main.hs` вызывает варианты для основных входов и печатает результаты.
- `test/Spec.hs` содержит проверки Haskell; `python/euler.py` — решения на Python, `python/test_euler.py` — их тесты.
- `fp-lab1.cabal` описывает библиотеку, программу и тесты Haskell.

## Задача 6. Квадрат суммы минус сумма квадратов

**Условие.** Найти разность между квадратом суммы и суммой квадратов натуральных чисел
от $1$ до $100$. Ответ: $25164150$.

**Идея.** Посчитать сумму $1, \ldots, n$ и сумму квадратов $1, \ldots, n$, затем вычесть. Варианты различаются
тем, как получаются эти суммы. Тип `Integer` — чтобы не было переполнения при больших $n$.

**Область определения.** $n$ — любое целое; при $n \le 0$ все варианты дают $0$.

### Хвостовая рекурсия

```haskell
sumSquareTail :: Integer -> Integer
sumSquareTail n = go 1 0 0
 where
  go i total squares
    | i > n = total * total - squares
    | otherwise = go (i + 1) (total + i) (squares + i * i)
```

Вызов `go` — последнее действие ветки, промежуточные суммы передаются аккумуляторами.

### Обычная рекурсия

```haskell
sumSquareRecursive :: Integer -> Integer
sumSquareRecursive n = total * total - sumSquares n
 where
  total = sumTo n
  sumTo k
    | k <= 0 = 0
    | otherwise = k + sumTo (k - 1)
  sumSquares k
    | k <= 0 = 0
    | otherwise = k * k + sumSquares (k - 1)
```

После вызова `sumTo (k - 1)` ещё нужно сложение, поэтому он не хвостовой.

### Генерация → фильтрация → свёртка

```haskell
sumSquareModular :: Integer -> Integer
sumSquareModular n = foldl' (+) 0 products
 where
  numbers = [1 .. n]
  pairs = [(i, j) | i <- numbers, j <- numbers]
  products = map (uncurry (*)) (filter (uncurry (/=)) pairs)
```

Квадрат суммы — это сумма произведений $i \cdot j$ по всем парам. Пары с $i = j$ дают сумму
квадратов, поэтому фильтр оставляет пары с $i \ne j$. Для положительного $n$
рассматривается $n^2$ пар; остальные варианты выполняют $O(n)$ арифметических операций.
Это оценки числа операций: стоимость работы с `Integer` зависит от размера чисел.

### Отображение map

```haskell
sumSquareMap :: Integer -> Integer
sumSquareMap n = total * total - sum squares
 where
  numbers = [1 .. n]
  squares = map (\x -> x * x) numbers
  total = sum numbers
```

### Списковое включение

```haskell
sumSquareComprehension :: Integer -> Integer
sumSquareComprehension n = total * total - sum [x * x | x <- [1 .. n]]
 where
  total = sum [1 .. n]
```

### Бесконечный список

```haskell
sumSquareInfinite :: Integer -> Integer
sumSquareInfinite n = total * total - sum (map (\x -> x * x) numbers)
 where
  numbers = takeWhile (<= n) [1 ..]
  total = sum numbers
```

`[1 ..]` ленивый: элементы создаются, только когда их запрашивает `takeWhile`,
и он останавливается на первом числе больше $n$.

## Задача 15. Маршруты по сетке

**Условие.** Сколько маршрутов ведёт из левого верхнего угла сетки $20 \times 20$ клеток в правый
нижний, если ходить только вправо и вниз? Ответ: $137846528820$.

**Идея.** Любой маршрут — это $2n$ шагов, из них ровно $n$ вправо. Маршрут однозначно задаётся
тем, какие $n$ шагов из $2n$ будут «вправо», поэтому ответ

$$
C(2n, n) = \frac{(n+1) \cdot \ldots \cdot (2n)}{n!}.
$$

В этих реализациях выбран `Integer`: уже при $n = 20$ промежуточное произведение
$21 \cdot \ldots \cdot 40$ не помещается в 64 бита.

**Область определения.** Математическая постановка рассматривает целое $n \ge 0$;
при $n = 0$ ответ $1$ (пустой маршрут). В `pathsInfinite` индексы `2*n` и `n`
преобразуются из `Integer` в ограниченный тип `Int` для `!!`, поэтому для слишком
больших $n$ преобразование не сохраняет исходное значение. Отрицательные $n$ не входят в постановку: например, при $n = -1$
вариант с треугольником Паскаля обращается по отрицательному индексу и падает,
остальные возвращают $1$.

### Хвостовая рекурсия

```haskell
pathsTail :: Integer -> Integer
pathsTail n = go 1 1 1
 where
  go i top bottom
    | i > n = top `div` bottom
    | otherwise = go (i + 1) (top * (n + i)) (bottom * i)
```

Аккумуляторы копят числитель $(n+1) \cdot \ldots \cdot (n+i)$ и знаменатель $1 \cdot \ldots \cdot i$; начинают с $1$ —
нейтрального элемента умножения.

### Обычная рекурсия

```haskell
pathsRecursive :: Integer -> Integer
pathsRecursive n = productFrom (n + 1) (2 * n) `div` productFrom 1 n
 where
  productFrom a b
    | a > b = 1
    | otherwise = a * productFrom (a + 1) b
```

### Генерация → фильтрация → свёртка

```haskell
pathsModular :: Integer -> Integer
pathsModular n = multiply (filter (> n) numbers) `div` multiply (filter (<= n) numbers)
 where
  numbers = [1 .. 2 * n]
  multiply = foldl' (*) 1
```

Генерируются числа $1, \ldots, 2n$, фильтр делит их на числитель $(> n)$ и знаменатель $(\le n)$,
свёртка перемножает. `multiply` — частичное применение `foldl'`: не хватает только списка.

### Отображение map

```haskell
pathsMap :: Integer -> Integer
pathsMap n = product (map (n +) [1 .. n]) `div` product [1 .. n]
```

### Списковое включение

```haskell
pathsComprehension :: Integer -> Integer
pathsComprehension n = product [n + i | i <- [1 .. n]] `div` product [1 .. n]
```

### Бесконечный список: треугольник Паскаля

```haskell
pathsInfinite :: Integer -> Integer
pathsInfinite n = pascal !! fromInteger (2 * n) !! fromInteger n
 where
  pascal = iterate (\row -> zipWith (+) (0 : row) (row ++ [0])) [1]
```

`pascal` — бесконечный список строк треугольника: следующая строка — сумма текущей,
сдвинутой вправо и влево. Из-за ленивости вычисляются только первые $2n + 1$ строк.
Элемент $n$ строки $2n$ равен $C(2n, n)$. Вычисление нужных строк требует $O(n^2)$
сложений; остальные варианты используют $O(n)$ арифметических операций. Стоимость
операции над `Integer` зависит от размера чисел.

## Реализация на Python

```python
"""Задачи Эйлера 6 и 15 обычными циклами — для сравнения с Haskell."""


def sum_square_difference(n: int) -> int:
    total = 0
    squares = 0
    for i in range(1, n + 1):
        total += i
        squares += i * i
    return total * total - squares


def lattice_paths(n: int) -> int:
    # row[x] — число маршрутов до узла x в текущей строке узлов.
    # В первой строке все единицы: вдоль края путь один.
    # В узел приходят сверху или слева: row[x] (сверху) += row[x - 1] (слева).
    row = [1] * (n + 1)
    for _ in range(n):
        for x in range(1, n + 1):
            row[x] += row[x - 1]
    return row[n]


if __name__ == "__main__":
    print(sum_square_difference(100))
    print(lattice_paths(20))
```

## Запуск и проверка

`app/Main.hs` вызывает каждый именованный вариант с входом 100 для задачи 6
и 20 для задачи 15. Для запуска из корня репозитория нужны `make`, `python3`,
GHC 9.14.1, Cabal 3.16.0.0, HLint 3.10 и Fourmolu 0.21.0.0, доступные в `PATH`.

```bash
make run
make check
```

По умолчанию Makefile берёт `cabal`, `ghc`, `hlint` и `fourmolu` из `PATH`.
Пути можно задать переменными `CABAL`, `GHC`, `HLINT` и `FOURMOLU`.
Cabal собирает код Haskell. `make run` запускает программу, а `make check`
проверяет форматирование и запускает HLint и тесты Haskell и Python.

Тесты Haskell сравнивают шесть вариантов каждой задачи с известными ответами;
для задачи 6 дополнительно используется формула при $n = 1, \ldots, 150$, для задачи 15 —
прямой перебор маршрутов на сетках до $6 \times 6$. Всего 1014 проверок, включая повторные
входы: $6 \times (6 + 150)$ для задачи 6 и $6 \times (6 + 7)$ для задачи 15. Python-решения
проверяются отдельно. GitHub Actions настроен на `make check` при `push`.

## Выводы

В задаче 6 разность можно представить суммой произведений с разными индексами:
это делает этапы генерации, фильтрации и свёртки явными, но требует рассмотреть
$n^2$ пар. В задаче 15 число маршрутов выражается биномиальным коэффициентом;
ленивый список строк Паскаля позволяет получить тот же результат по индексу.
В Python число путей считается по строкам сетки с изменяемым массивом.

Хвостовая рекурсия передаёт промежуточное состояние в аккумуляторах, но в Haskell
сама по себе не гарантирует постоянную память: ленивые аккумуляторы могут копить
отложенные вычисления. `map` и списковое включение дают разные записи обработки
списка. Для больших промежуточных произведений используется `Integer`, поэтому
стоимость арифметической операции также зависит от размера числа. Ленивый список
можно повторно обходить, пока сохранена ссылка на него; итератор Python расходует
состояние при обходе.

Внедрение Cabal и GHCup позволило использовать штатные средства экосистемы Haskell, упростить сборку проекта и настройку окружения, разгрузив более универсальный Make и оставив ему задачу координации сборки, тестирования и проверок качества кода.
