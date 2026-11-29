# README — LogicFusion

28 nov 2026 · @Laspri

## 1. Descripción general

**LogicFusion** es un lenguaje imperativo con tipado estático implementado como intérprete en Racket usando la biblioteca `eopl`. Procesa un programa completo, evalúa sus definiciones en orden y retorna el valor que produce el procedimiento `main`, que debe estar definido en el bloque `PROGRAM`.

El intérprete se apoya en tres pilares:

- **Especificación léxica** (`scanner-spec-logicfusion`): tokeniza el texto fuente.
- **Especificación sintáctica** (`gramatica-logicfusion`): define la gramática con SLLGEN y produce el árbol de sintaxis abstracta (ASA).
- **Evaluador**: recorre el ASA y computa valores, resolviendo tipos, referencias y procedimientos.

## 2. Requisitos

- [Racket](https://racket-lang.org/) con el paquete `eopl` instalado.
- El archivo fuente debe comenzar con `#lang eopl`.

## 3. Cómo ejecutar

Al cargar el archivo en DrRacket o ejecutarlo desde la terminal, el intérprete entra en un **REPL interactivo** indicado por el prompt `-->`:

```
--> GLOBALS { int x = 10; } PROGRAM { proc main = lambda () { return x * 2; }; }
20
```

Herramientas de inspección:

```racket
; Ver el ASA sin evaluar
(scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main = lambda () { return a + 1; }; }")

; Ver únicamente los tokens generados por el scanner
(just-scan "GLOBALS { int a = 5; }")
```

## 4. Especificación léxica

Definida en `scanner-spec-logicfusion`. Cada regla tiene la forma `(nombre (expresión-regular) acción)`.

|   |   |   |
|---|---|---|
|Token|Expresión regular|Acción|
|`espacio-blanco`|`whitespace`|`skip` — ignorado|
|`comentario`|`$` seguido de cualquier carácter hasta fin de línea|`skip` — ignorado|
|`decimal-positivo`|Dígitos, punto, dígitos|`number`|
|`decimal-negativo`|`-` seguido de dígitos, punto, dígitos|`number`|
|`entero-positivo`|Uno o más dígitos|`number`|
|`entero-negativo`|`-` seguido de uno o más dígitos|`number`|
|`identificador`|Letra, seguida de letras, dígitos, `?` o `-letra/dígito`|`symbol`|
|`texto`|Caracteres entre comillas dobles|`string`|

**Notas:**

- Los identificadores permiten guiones medios en el interior siempre que vayan seguidos de letra o dígito (`mi-variable`, `es-par?`). Un guion al inicio es reconocido como número negativo.
- El carácter `$` inicia un comentario de línea; todo lo que sigue hasta el salto de línea es ignorado.
- El scanner conserva las comillas en el lexema del token `texto`. La función auxiliar `quitar-comillas` las elimina en tiempo de evaluación.

## 5. Gramática BNF

```
programa     ::= "GLOBALS" "{" { definicion } "}"
                 "PROGRAM" "{" { definicion } "}"

definicion   ::= tipo identificador "=" expresion ";"
               | "const" tipo identificador "=" expresion ";"

tipo           ::= tipo-primitivo | tipo-compuesto
tipo-primitivo ::= "int" | "float" | "string" | "bool" | "void"
tipo-compuesto ::= "sat" | "proc"
                 | "list" "<" tipo-primitivo ">"
                 | "vector" "<" tipo-primitivo ">"
                 | "dict" "<" tipo-primitivo "," tipo-primitivo ">"

expresion    ::= operando { primitiva-binaria operando }
               | "set" identificador "->" expresion

operando     ::= dato-primitivo
               | identificador resto-identificador
               | "lambda" "(" { tipo identificador "," } ")"
                 "{" "return" expresion ";" "}"
               | "if" "(" expresion ")" "{" expresion "}"
                 "else" "{" expresion "}"
               | "switch" "(" expresion ")" "{"
                   { "case" expresion ":" "{" expresion "}" }
                   "default" ":" "{" expresion "}" "}"
               | primitiva-unaria "(" expresion ")"
               | "(" contenido-parentesis ")"
               | "empty" | "empty?" "(" expresion ")"
               | "make-list" "(" expresion "," expresion ")"
               | "list?" "(" expresion ")"
               | "head" "(" expresion ")" | "tail" "(" expresion ")"
               | "append" "(" expresion "," expresion ")"
               | "ref-list" "(" expresion "," expresion ")"
               | "length" "(" expresion ")"
               | "{" { expresion ":" expresion "," } "}"   (diccionario literal)
               | "create-dict" "(" ")"
               | "dict?" "(" expresion ")"
               | "ref-dict" "(" expresion "," expresion ")"
               | "set-dict" "(" identificador "," expresion "," expresion ")"
               | "keys" "(" expresion ")" | "values" "(" expresion ")"
               | "BLOCK" "{" expresion ";" { expresion ";" } "}"
               | "LOCALS" "{" definicion { definicion } "}"
                 "{" expresion ";" { expresion ";" } "}"

contenido-parentesis ::= <vacío> | expresion resto-parentesis
resto-parentesis     ::= <vacío> | "," { expresion "," }

resto-identificador ::= <vacío>                        (variable: x)
                      | "(" { expresion "," } ")"       (invocación: f(a, b))

dato-primitivo ::= entero | decimal | texto | "True" | "False"

primitiva-binaria ::= "+" | "~" | "/" | "*" | "%" | "concat"
                    | ">" | "<" | ">=" | "<=" | "!=" | "=="
                    | "and" | "or"

primitiva-unaria  ::= "longitud" | "add1" | "sub1" | "neg"
```

### Semántica de los paréntesis

|   |   |
|---|---|
|Sintaxis|Significado|
|`()`|Lista vacía|
|`(e)`|Agrupación — retorna el valor de `e`|
|`(e,)`|Lista de un elemento|
|`(e1, e2, ...)`|Lista de varios elementos|

### Precedencia de operadores binarios

De mayor a menor prioridad (asociatividad a izquierda en todos los niveles):

1. `*` `/` `%`
2. `+` `~`
3. `concat`
4. `>` `<` `>=` `<=` `!=` `==`
5. `and`
6. `or`

**Importante:** las comparaciones no se encadenan. `1 < 2 < 3` se evalúa como `(1 < 2) < 3`, es decir `True < 3`, lo que produce un error de tipos. `set` tiene la precedencia más baja; para usarlo dentro de una operación aritmética debe ir entre paréntesis: `1 + (set x -> 5)`. `if` es un operando, por lo que puede usarse dentro de operaciones: `10 + if (True) { 1 } else { 2 } * 3` → `13`.

## 6. Sistema de tipos

### Tipos primitivos

|   |   |   |
|---|---|---|
|Tipo LogicFusion|Tipo Racket|Literales|
|`int`|entero exacto (`integer?` y `exact?`)|`0`, `42`, `-7`|
|`float`|número real (`real?`)|`3.14`, `-0.5`|
|`string`|cadena (`string?`)|`"hola"`, `""`|
|`bool`|booleano (`boolean?`)|`True`, `False`|
|`void`|cualquier valor|—|

### Tipos compuestos

|   |   |   |
|---|---|---|
|Tipo LogicFusion|Tipo Racket|Ejemplo|
|`list<T>`|lista (`list?`) con todos los elementos de tipo T|`list<int>`, `list<string>`|
|`vector<T>`|vector (`vector?`)|`vector<float>`|
|`dict<K,V>`|`diccionario?` — claves de tipo K, valores de tipo V|`dict<string, int>`|
|`proc`|`procedimiento?` — clausura creada con `lambda`|—|
|`sat`|reservado|—|

La validación de `list<T>` verifica el tipo de cada elemento. `dict<K,V>` valida todas las claves y todos los valores. Las constantes declaradas con `const` no pueden ser reasignadas; intentar hacerlo con `set` produce un error en tiempo de ejecución.

### Coerción (`coercionar-tipo`)

- `float` ← cualquier número: `exact->inexact` (convierte `int` a `float` al declarar o asignar).
- `int` ← decimal: sin coerción automática; asignar `5.0` a un `int` falla en validación.
- `string`, `bool`, `void`, listas, vectores y diccionarios: sin cambio.

La coerción se aplica al crear una variable (`evaluar-definicion`) y al asignarla (`aplicar-asignacion`), pero **no** cambia el tipo declarado.

## 7. Estructura de un programa

Todo programa LogicFusion tiene exactamente dos bloques. El resultado del programa es el valor que retorna `main`, que **debe** definirse en `PROGRAM` como un procedimiento sin parámetros.

```
GLOBALS {
    $ Definiciones accesibles en todo el programa
    int base = 10;
    const float pi = 3.14;
}
PROGRAM {
    $ Definiciones del bloque principal
    proc main = lambda () { return pi * base * base; };
}
```

- El bloque `GLOBALS` se evalúa primero y construye el ambiente global.
- El bloque `PROGRAM` se evalúa en el ambiente extendido por `GLOBALS`.
- El intérprete busca `main` en el ambiente final, verifica que sea un `proc` y lo invoca sin argumentos (`invocar-main`).
- Si `main` no existe o no es un procedimiento, se lanza un error descriptivo.
- Los procedimientos definidos con `lambda` en un bloque ven a todos los definidos antes **y** después en ese mismo bloque (recursión mutua), porque `recorrer-definiciones-bloque` reapunta las clausuras al ambiente más reciente con cada nueva definición.

## 8. Expresiones y operandos

### Definición de variable

```
tipo identificador = expresion;
```

```
int x = 5 * 2;
string saludo = "hola" concat " mundo";
bool activo = True;
```

### Definición de constante

```
const tipo identificador = expresion;
```

```
const int MAX = 100;
const float PI = 3.14159;
```

### Procedimientos (`lambda`)

Un procedimiento es un valor de tipo `proc`. Se define como cualquier variable:

```
proc f = lambda (int x, float y) { return x + y; };
```

El cuerpo es **una sola expresión** tras `return`. Para varias expresiones se usa `BLOCK` o `LOCALS`:

```
proc triangle = lambda (float base, float height) {
    return LOCALS { float area = 0; } {
        set area -> base * height / 2;
        area;
    };
};
```

Características:

- Alcance estático: la clausura captura el ambiente donde se creó el `lambda`.
- Paso por valor: asignar un parámetro dentro del cuerpo no afecta la variable del invocador.
- Recursión directa y mutua: dentro de un bloque, los `lambda` se reapuntan al ambiente más reciente, por lo que `esPar` puede llamar a `esImpar` aunque esté definido después.
- Orden superior: un `proc` puede recibirse como parámetro o retornarse como valor.

### Invocación

```
f(arg1, arg2)
```

El identificador se resuelve en el ambiente; si no es un `proc`, se lanza un error. Los argumentos se evalúan de izquierda a derecha, se coerciona cada uno al tipo de su parámetro y se validan.

### Asignación (`set`)

Modifica el valor de una variable ya definida. No funciona sobre constantes. Aplica coerción al nuevo valor.

```
set identificador -> expresion
```

Dentro de una operación requiere paréntesis:

```
int r = 1 + (set x -> 5);
```

### BLOCK

Evalúa una secuencia de expresiones y retorna el valor de la última. Requiere al menos una expresión.

```
BLOCK {
    expresion1;
    expresion2;
    expresionN;
}
```

### LOCALS

Define variables locales visibles solo dentro del cuerpo. Requiere al menos una definición y al menos una expresión.

```
int r = LOCALS {
    int temp = 5;
    int doble = temp * 2;
} {
    doble + 1;
};
```

## 9. Primitivas

### Primitivas binarias

|   |   |   |   |
|---|---|---|---|
|Operador|Nombre|Tipos válidos|Resultado|
|`+`|suma|`int`, `float`|`int` o `float`|
|`~`|resta|`int`, `float`|`int` o `float`|
|`*`|multiplicación|`int`, `float`|`int` o `float`|
|`/`|división|`int`, `float`|`int` si ambos son `int`; `float` si alguno es `float`|
|`%`|módulo (resto)|`int`|`int`|
|`concat`|concatenación|`string`|`string`|
|`>` `<` `>=` `<=`|comparación de orden|`int`, `float`, `bool`|`bool`|
|`==` `!=`|igualdad|`int`, `float`, `bool`|`bool`|
|`and`|conjunción lógica|`bool` o número|`bool`|
|`or`|disyunción lógica|`bool` o número|`bool`|

**División (`dividir`):** `int / int` usa `quotient` (división entera, como en C); si alguno es `float`, convierte ambos con `exact->inexact` y usa `/`. Divisor `0` → error.

**Módulo (`modular`):** exige dos enteros exactos y usa `remainder`. Si alguno es `float`, aplica el módulo decimal (`a - b * floor(a/b)`). Divisor `0` → error.

**Comparaciones (`condicional?`):** dos números se comparan por valor (`1 == 1.0` es `True`); dos booleanos se convierten a `0`/`1`; bool contra número lanza un error explicativo (encadenamiento de comparaciones no soportado).

**`and` / `or`:** evalúan ambos operandos (no hay cortocircuito); retornan `bool` usando `valor-verdad?` sobre cada operando.

### Primitivas unarias

|   |   |   |   |
|---|---|---|---|
|Operador|Tipos válidos|Resultado|Ejemplo|
|`longitud(e)`|`string`|`int` — número de caracteres|`longitud("hola")` → `4`|
|`add1(e)`|`int`, `float`|mismo tipo + 1|`add1(7)` → `8`|
|`sub1(e)`|`int`, `float`|mismo tipo − 1|`sub1(3.0)` → `2.0`|
|`neg(e)`|`bool`, `int`/`float`|`bool` — negación lógica|`neg(True)` → `False`, `neg(0)` → `True`|

`neg` sobre números: `0` es falso (`neg(0)` es `True`), cualquier otro número es verdadero (`neg(5)` es `False`).

## 10. Operaciones sobre listas

Las listas son listas enlazadas construidas recursivamente con `make-list` y `empty`.

|   |   |   |
|---|---|---|
|Operación|Sintaxis|Descripción|
|Lista vacía|`empty`|Retorna `()`|
|¿vacía?|`empty?(lst)`|`True` si `lst` es vacía|
|Construir|`make-list(elem, lst)`|Agrega `elem` al frente de `lst`|
|¿es lista?|`list?(e)`|`True` si `e` es una lista|
|Cabeza|`head(lst)`|Primer elemento de `lst`|
|Cola|`tail(lst)`|`lst` sin el primer elemento|
|Unir|`append(lst1, lst2)`|Concatena dos listas|
|Acceso|`ref-list(lst, pos)`|Elemento en la posición `pos` (desde 0)|
|Longitud|`length(lst)`|Número de elementos|

```
GLOBALS { }
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            list<int> nums = make-list(1, make-list(2, make-list(3, empty)));
        } {
            ref-list(nums, 1);  $ 2
        };
    };
}
```

### Sintaxis de paréntesis para listas

|   |   |
|---|---|
|Expresión|Resultado|
|`()`|Lista vacía|
|`(42,)`|Lista de un elemento: `(42)`|
|`(1, 2, 3,)`|Lista de tres elementos|
|`(e)`|Agrupación — retorna el valor de `e`, **no** una lista|

## 11. Diccionarios

Un diccionario guarda una caja interna con dos campos paralelos: una lista de claves (inmutable) y un vector de valores (mutable). Actualizar un valor existente usa `vector-set!`; agregar una clave nueva reemplaza ambos campos con versiones más largas.

|   |   |   |
|---|---|---|
|Operación|Sintaxis|Descripción|
|Literal|`{k1: v1, k2: v2}`|Crea un diccionario con pares clave:valor|
|Vacío|`create-dict()`|Diccionario sin entradas|
|¿es dict?|`dict?(e)`|`True` si `e` es un diccionario|
|Acceder|`ref-dict(d, clave)`|Valor asociado a `clave`; error si no existe|
|Claves|`keys(d)`|Lista de claves (en orden de inserción)|
|Valores|`values(d)`|Lista de valores (en orden de inserción)|
|Insertar/actualizar|`set-dict(id, clave, valor)`|Si `clave` existe, actualiza; si no, agrega|

`set-dict` recibe el **identificador** de la variable (no la expresión) para validar el tipo declarado `dict<K,V>`: la clave debe ser de tipo K y el valor de tipo V. Con `dict<K,void>` no se valida el tipo del valor.

```
GLOBALS {
    dict<string, int> edades = {"Juan": 25, "Ana": 30};
}
PROGRAM {
    proc main = lambda () {
        return BLOCK {
            set-dict(edades, "Juan", 26);
            ref-dict(edades, "Juan");  $ 26
        };
    };
}
```

Las claves en un literal no pueden repetirse; hacerlo lanza un error en tiempo de creación. La comparación de claves usa `valores-iguales?` (igual que `switch`).

## 12. Estructuras de control

### Condicional `if / else`

`if` es un **operando**, por lo que puede usarse dentro de operaciones aritméticas. La condición puede ser `bool` o número (`0` es falso, cualquier otro número es verdadero).

```
if (expresion-condicion) { expresion-verdadera } else { expresion-falsa }
```

```
GLOBALS { int edad = 20; }
PROGRAM {
    proc main = lambda () {
        return if (edad >= 18) { "Mayor" } else { "Menor" };
    };
}
```

`if` anidado (sin `else if` — se escribe como `else { if ... }`):

```
return if (edad < 13) {
    "Niño"
} else {
    if (edad < 18) { "Adolescente" } else { "Adulto" }
};
```

Como operando en una expresión aritmética:

```
int r = 10 + if (True) { 1 } else { 2 } * 3;
$ Resultado: 10 + (1 * 3) = 13
```

### `switch`

Compara el valor de una expresión con cada `case` en orden y evalúa el primer cuerpo que coincida. Si ninguno coincide, evalúa `default`. El `default` es **obligatorio**.

```
switch (expresion) {
    case valor1: { expresion1 }
    case valor2: { expresion2 }
    default:     { expresion-default }
}
```

```
GLOBALS { string color = "rojo"; }
PROGRAM {
    proc main = lambda () {
        return switch (color) {
            case "rojo":  { "Para" }
            case "verde": { "Sigue" }
            default:      { "Color inválido" }
        };
    };
}
```

Los valores de los `case` son expresiones arbitrarias evaluadas en orden. La comparación usa `valores-iguales?`: `=` entre números, `string=?` entre cadenas, `eq?` entre booleanos. Valores de tipos distintos no son iguales (`#f`).

## 13. Procedimientos

Un procedimiento es un valor de tipo `proc` representado como clausura (`clausura`): guarda los tipos y nombres de sus parámetros, el cuerpo (una sola expresión) y el ambiente donde se creó (alcance estático).

### Definición y `main`

Todos los procedimientos se definen igual; `main` no es un caso especial en la sintaxis:

```
proc factorial = lambda (int n) {
    return if (n <= 1) { 1 } else { n * factorial(n ~ 1) };
};
proc main = lambda () { return factorial(5); };
```

### Recursión directa

Un `lambda` puede llamarse a sí mismo por nombre. `recorrer-definiciones-bloque` reapunta la clausura al ambiente más reciente tras cada definición, así que el nombre ya está ligado cuando el cuerpo se ejecuta.

### Recursión mutua

Dos procedimientos que se llaman entre sí deben estar en el mismo bloque (`GLOBALS` o `PROGRAM`). El mecanismo de reapuntado (`reapuntar-clausuras`) garantiza que cada clausura ve el ambiente completo del bloque, aunque el otro procedimiento esté definido después.

```
proc esPar  = lambda (int n) { return if (n == 0) { True }  else { esImpar(n ~ 1) }; };
proc esImpar = lambda (int n) { return if (n == 0) { False } else { esPar(n ~ 1) };   };
proc main = lambda () { return esPar(4); };  $ True
```

### Procedimientos como valores (orden superior)

Un `proc` puede pasarse como argumento o retornarse:

```
proc doble   = lambda (int x)              { return x * 2; };
proc aplicar = lambda (proc g, int x)      { return g(x); };
proc main    = lambda ()                   { return aplicar(doble, 7); };  $ 14
```

Un procedimiento que retorna otro (clausura que captura el entorno):

```
proc sumador = lambda (int n) { return lambda (int x) { return x + n; }; };
proc mas5    = sumador(5);
proc main    = lambda () { return mas5(10); };  $ 15
```

### Paso por valor

Asignar un parámetro dentro del cuerpo no afecta la variable del invocador:

```
proc cambiar = lambda (int x) { return BLOCK { set x -> 99; x; }; };
proc main = lambda () {
    return BLOCK { cambiar(x); x; };  $ x global sigue siendo 5
};
```

## 14. Ambientes y referencias

El intérprete implementa un modelo de **paso por valor con mutación explícita** mediante referencias.

### Estructura del ambiente

Cada marco (`ambiente-extendido`) almacena cuatro vectores paralelos más el ambiente anterior:

|   |   |   |
|---|---|---|
|Campo|Tipo|Contenido|
|`tipos`|`vector`|Tipo declarado de cada variable|
|`simbolos`|`list`|Nombre de cada variable|
|`valores`|`vector`|Referencia mutable al valor actual|
|`es-const`|`vector`|`#t` si la variable es constante|
|`amb`|`Amb`|Ambiente anterior (cadena)|

Los marcos se encadenan: cada `ambiente-extendido` apunta al anterior, terminando en `ambiente-vacio`.

### Referencias

La mutación se implementa con el tipo `referencia`:

```racket
(define-datatype referencia referencia?
  (a-ref (posicion integer?)
         (vector vector?)))
```

Una referencia guarda la **posición** dentro del vector de valores y el **vector** mismo. Leer: `deref`. Mutar: `setref!`.

### Búsqueda y asignación

- `aplicar-ambiente` → valor actual (usa `deref`).
- `aplicar-ambiente-referencia` → la referencia (permite leer y mutar).
- `buscar-ligadura-para-modificar` → `(referencia, tipo, es-const)`; lo usa `aplicar-asignacion`.
- `aplicar-asignacion` valida que no sea constante y que el nuevo valor respete el tipo (con coerción previa) antes de `setref!`.
- `existe-ligadura?` → `#t`/`#f` sin lanzar error; usada por `invocar-main`.

## 15. Referencia de procedimientos del intérprete

Notación: `Dom -> Cod`. Abreviaturas: `V` = valor, `N` = número, `B` = booleano, `S` = cadena, `L(X)` = lista de X, `E` = expresión (nodo del ASA), `Amb` = ambiente, `PB` = primitiva binaria, `PU` = primitiva unaria, `Ref` = referencia, `Proc` = procedimiento, `Sym` = símbolo, `T` = tipo.

|   |   |   |
|---|---|---|
|Procedimiento|Propósito|Firma|
|`evaluar-programa`|Punto de entrada; evalúa `GLOBALS`, luego `PROGRAM`, invoca `main`.|`Programa -> V`|
|`invocar-main`|Busca `main` en el ambiente final y lo invoca sin argumentos.|`Amb -> V`|
|`obtener-ultimo-valor`|Valor de la variable más reciente (posición 0 del marco más externo). Legado; ya no es el resultado del programa.|`Amb -> V`|
|`recorrer-lista-definicion`|Evalúa una lista de definiciones en orden extendiendo el ambiente.|`L(Def) × Amb -> Amb`|
|`recorrer-definiciones-bloque`|Bucle de `recorrer-lista-definicion`; reapunta clausuras tras cada definición.|`L(Def) × Amb × L(Par) -> Amb`|
|`reapuntar-clausuras`|Actualiza el ambiente de cada clausura pendiente al ambiente más reciente.|`L(Par) × Amb -> L(Par)`|
|`definicion-lambda?`|`#t` si la expresión de la definición es un `lambda` directo.|`Def -> B`|
|`valores-eslabon`|Vector de valores del primer eslabón de un ambiente extendido.|`Amb -> Vector`|
|`evaluar-definicion`|Evalúa, coerciona y valida; crea un marco nuevo.|`Def × Amb -> Amb`|
|`extender-ambiente-definicion`|Crea el eslabón de una sola definición.|`T × Sym × V × B × Amb -> Amb`|
|`es-lambda?`|`#t` si la expresión es un `operando-lambda` sin operaciones.|`E -> B`|
|`cambiar-ambiente-clausura`|Retorna una clausura igual con un ambiente nuevo.|`Proc × Amb -> Proc`|
|`validar-tipo`|Verifica que un valor corresponda al tipo declarado.|`T × V -> B`|
|`todos-del-tipo?`|`#t` si todos los valores de la lista son de un tipo primitivo dado.|`TP × L(V) -> B`|
|`evaluar-dato-primitivo`|Literales e identificadores.|`DatoPrimitivo × Amb -> V`|
|`evaluar-expresion`|Despacha entre asignación y expresión con operaciones.|`E × Amb -> V`|
|`evaluar-operando`|Despacha sobre la variante de operando.|`Operando × Amb -> V`|
|`evaluar-invocacion`|Resuelve el `proc` y aplica los argumentos evaluados.|`Sym × L(E) × Amb -> V`|
|`evaluar-cuerpo-secuencia`|Evalúa en orden; retorna el último valor.|`E × L(E) × Amb -> V`|
|`evaluar-primitiva-binaria`|Despacha sobre la primitiva binaria.|`PB × V × V -> V`|
|`evaluar-primitiva-unaria`|Despacha sobre la primitiva unaria.|`PU × V -> V`|
|`operar-numeros`|Guarda de tipo para operaciones binarias numéricas.|`Sym × Proc × V × V -> N`|
|`operar-numero`|Versión unaria de `operar-numeros`.|`Sym × Proc × V -> N`|
|`dividir`|División entera o decimal según los tipos.|`V × V -> N`|
|`modular`|Módulo entero o decimal.|`V × V -> N`|
|`entero?`|`#t` si el valor es entero exacto de Racket.|`V -> B`|
|`concatenar`|Une dos cadenas.|`V × V -> S`|
|`coercionar-tipo`|Ajusta el valor al tipo declarado (`int`→`float`).|`T × V -> V`|
|`longitud-de-cadena`|`string-length` con guarda de tipo.|`V -> N`|
|`negar-valor`|Negación lógica: `bool` o número.|`V -> B`|
|`condicional?`|Aplica un operador de comparación a dos valores.|`Sym × V × V -> B`|
|`comparar-numeros`|Aplica el operador de comparación a dos números.|`Sym × N × N -> B`|
|`valor-verdad?`|Interpreta un valor como condición (`bool` o número).|`V -> B`|
|`valores-iguales?`|Igualdad usada por `switch` y diccionarios.|`V × V -> B`|
|`evaluar-switch`|Recorre `case`s; retorna el cuerpo del primero que coincide o `default`.|`V × L(E) × L(E) × E × Amb -> V`|
|`aplicar-ambiente`|Busca y retorna el valor actual.|`Amb × Sym -> V`|
|`aplicar-ambiente-referencia`|Busca y retorna la referencia.|`Amb × Sym -> Ref`|
|`existe-ligadura?`|`#t` si el símbolo está ligado en el ambiente.|`Amb × Sym -> B`|
|`buscar-ligadura-para-modificar`|Retorna `(Ref, T, B)` para `set`.|`Amb × Sym -> (Ref × T × B)`|
|`aplicar-asignacion`|Implementa `set id -> expr`.|`Sym × Amb × V -> V`|
|`deref` / `primitiva-deref`|Lee el valor de una referencia.|`Ref -> V`|
|`setref!` / `primitiva-setref`|Muta el valor de una referencia.|`Ref × V -> void`|
|`aplicar-procedimiento`|Valida aridad y tipos; evalúa el cuerpo en un nuevo marco.|`Proc × L(V) × Sym -> V`|
|`validar-argumentos`|Verifica tipo de cada argumento.|`L(T) × L(Sym) × L(V) × Sym -> B`|
|`construir-diccionario`|Crea un diccionario verificando claves únicas.|`L(V) × L(V) -> Dic`|
|`poner-en-diccionario!`|Actualiza o agrega un par clave-valor.|`Dic × V × V -> Dic`|
|`buscar-en-diccionario`|Retorna el valor de una clave o lanza error.|`Dic × V -> V`|
|`aplicar-set-dict`|Implementa `set-dict` con validación de tipos.|`Sym × Amb × V × V -> Dic`|
|`quitar-comillas`|Elimina las comillas del lexema `texto`.|`S -> S`|
|`nombre-tipo-valor`|Nombre del tipo LogicFusion de un valor.|`V -> S`|
|`mostrar-valor`|Formatea un valor para mensajes de error.|`V -> V`|
|`list-index`|Posición del primer elemento que cumple un predicado.|`Pred × L -> N o #f`|
|`list-find-position` / `rib-find-position`|Posición de un símbolo en una lista.|`Sym × L(Sym) -> N o #f`|
|`es-multiplicacion-division?`|`#t` para `*`, `/`, `%`.|`PB -> B`|
|`es-suma-resta?`|`#t` para `+`, `~`.|`PB -> B`|
|`es-concat?`|`#t` para `concat`.|`PB -> B`|
|`es-comparacion?`|`#t` para `>`, `<`, `>=`, `<=`, `==`, `!=`.|`PB -> B`|
|`es-conjuncion?`|`#t` para `and`.|`PB -> B`|
|`es-disyuncion?`|`#t` para `or`.|`PB -> B`|
|`reducir-nivel`|Aplica las primitivas de un nivel de precedencia.|`L(V) × L(PB) × Pred -> (L(V) × L(PB))`|
|`evaluar-secuencia`|Aplica seis niveles de precedencia en cascada.|`L(V) × L(PB) -> V`|

## 16. Ejemplos de uso

Todos los ejemplos se pueden pegar directamente en el REPL (`-->`) o pasarse a `scan&parse`. Dentro de `scan&parse` las cadenas de LogicFusion llevan `\"hola\"`; en el REPL van sin barra: `"hola"`.

### Primitivas y precedencia

```
--> GLOBALS { } PROGRAM { proc main = lambda () { return 2 + 3 * 4; }; }
14
--> GLOBALS { } PROGRAM { proc main = lambda () { return 10 % 3; }; }
1
--> GLOBALS { } PROGRAM { proc main = lambda () { return "hola" concat " mundo"; }; }
"hola mundo"
--> GLOBALS { } PROGRAM { proc main = lambda () { return True and False or True; }; }
#t
```

### Variables, constantes y `set`

```
--> GLOBALS { int x = 0; } PROGRAM {
    proc main = lambda () {
        return BLOCK { set x -> 42; x; };
    };
}
42
```

### Listas

```
--> GLOBALS { } PROGRAM {
    proc main = lambda () {
        return LOCALS {
            list<int> nums = (1, 2, 3,);
        } {
            length(nums);
        };
    };
}
3
```

### Diccionarios

```
--> GLOBALS { dict<string, int> edades = {"Juan": 25, "Ana": 30}; }
PROGRAM {
    proc main = lambda () {
        return BLOCK {
            set-dict(edades, "Juan", 26);
            ref-dict(edades, "Juan");
        };
    };
}
26
```

### `if` / `switch`

```
--> GLOBALS { int n = 2; } PROGRAM {
    proc main = lambda () {
        return switch (n) {
            case 1: { "uno" }
            case 1 + 1: { "dos" }
            default: { "otro" }
        };
    };
}
"dos"
```

### Procedimientos y recursión

```
--> GLOBALS {
    proc factorial = lambda (int n) {
        return if (n <= 1) { 1 } else { n * factorial(n ~ 1) };
    };
} PROGRAM {
    proc main = lambda () { return factorial(5); };
}
120
```

### Recursión mutua

```
--> GLOBALS {
    proc esPar  = lambda (int n) { return if (n == 0) { True }  else { esImpar(n ~ 1) }; };
    proc esImpar = lambda (int n) { return if (n == 0) { False } else { esPar(n ~ 1) }; };
} PROGRAM {
    proc main = lambda () { return esPar(4); };
}
#t
```

### Errores comunes

```
$ Sin main → error descriptivo
GLOBALS { } PROGRAM { }

$ Argumento de tipo incorrecto
proc sq = lambda (int x) { return x * x; };
proc main = lambda () { return sq("hola"); };

$ Comparación encadenada → 1 < 2 < 3 evalúa (1<2)<3 = True<3 → error
proc main = lambda () { return 1 < 2 < 3; };

$ Constante inmutable
const int MAX = 100;
proc main = lambda () { return set MAX -> 200; };
```

## 17. Pendientes

- **`sat`** — tipo declarado en la gramática pero sin semántica implementada.
- **`vector<T>`** — el tipo se valida como `vector?`, pero no hay primitivas para crear ni acceder a vectores desde LogicFusion.
- **Cortocircuito en `and` / `or`** — actualmente se evalúan ambos operandos. Una implementación correcta debería cortocircuitar como en la mayoría de los lenguajes.
- **`set-dict` como expresión** — actualmente `set-dict` es un operando (recibe el identificador, no una expresión); no se puede encadenar directamente como resultado de otra expresión.
- **Tipos de retorno en `proc`** — no se anota ni valida el tipo de retorno de un procedimiento; `void` y `proc` se aceptan como tipo declarado de una variable lambda, pero no hay chequeo formal del tipo de retorno.
- **Módulo con `float`** — `modular` acepta operandos `float` vía `modulo-decimal`, pero la gramática BNF del README original restringía `%` a `int`. El comportamiento actual es más permisivo.