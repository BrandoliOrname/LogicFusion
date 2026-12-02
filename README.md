# README — LogicFusion

## 1. Descripción general

**LogicFusion** es un lenguaje imperativo con tipado estático implementado como intérprete en Racket usando la biblioteca `eopl`. Procesa un programa completo, evalúa sus definiciones en orden y retorna el valor que produce el procedimiento `main`, definido obligatoriamente en el bloque `PROGRAM`.

El intérprete se apoya en tres pilares:

- **Especificación léxica** (`scanner-spec-logicfusion`): tokeniza el texto fuente.
- **Especificación sintáctica** (`gramatica-logicfusion`): define la gramática con SLLGEN y produce el árbol de sintaxis abstracta (ASA).
- **Evaluador**: recorre el ASA y computa valores, resolviendo tipos, referencias y procedimientos.

---

## 2. Requisitos

- [Racket](https://racket-lang.org/) con el paquete `eopl` instalado.
- El archivo fuente debe comenzar con `#lang eopl`.

---

## 3. Cómo ejecutar

Al cargar el archivo en DrRacket o ejecutarlo desde la terminal, el intérprete entra en un **REPL interactivo** indicado por el prompt `-->`:

```
--> GLOBALS { int x = 10; } PROGRAM { proc main = lambda () { return x * 2; }; }
20
```

Herramientas de inspección disponibles desde Racket:

```racket
; Ver el ASA sin evaluar
(scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main = lambda () { return a + 1; }; }")

; Ver únicamente los tokens generados por el scanner
(just-scan "GLOBALS { int a = 5; }")
```

---

## 4. Especificación léxica

Definida en `scanner-spec-logicfusion`. Cada regla tiene la forma `(nombre (expresión-regular) acción)`.

|Token|Expresión regular|Acción|
|---|---|---|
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

---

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
               | "{" { expresion ":" expresion "," } "}"
               | "create-dict" "(" ")"
               | "dict?" "(" expresion ")"
               | "ref-dict" "(" expresion "," expresion ")"
               | "set-dict" "(" identificador "," expresion "," expresion ")"
               | "keys" "(" expresion ")" | "values" "(" expresion ")"
               | "[" { expresion "," } "]"
               | "make-vector" "(" expresion ")"
               | "vector?" "(" expresion ")"
               | "ref-vector" "(" expresion "," expresion ")"
               | "set-vector" "(" identificador "," expresion "," expresion ")"
               | "append-vector" "(" identificador "," expresion ")"
               | "delete-val-vector" "(" expresion "," expresion ")"
               | "insert-val-vector" "(" identificador "," expresion "," expresion ")"
               | "FNC" entero "(" clausula { "and" clausula } ")"
               | "solve" "(" expresion ")"
               | "while" "(" expresion ")" "{" expresion ";" { expresion ";" } "}"
               | "for" "(" expresion ";" expresion ";" expresion ")"
                 "{" expresion ";" { expresion ";" } "}"
               | "print" "(" expresion ")"
               | "BLOCK" "{" expresion ";" { expresion ";" } "}"
               | "LOCALS" "{" definicion { definicion } "}"
                 "{" expresion ";" { expresion ";" } "}"

contenido-parentesis ::= <vacío> | expresion resto-parentesis
resto-parentesis     ::= <vacío> | "," { expresion "," }

resto-identificador ::= <vacío>
                      | "(" { expresion "," } ")"

dato-primitivo ::= entero | decimal | texto | "True" | "False"

primitiva-binaria ::= "+" | "~" | "/" | "*" | "%" | "concat"
                    | ">" | "<" | ">=" | "<=" | "!=" | "=="
                    | "and" | "or"

primitiva-unaria  ::= "longitud" | "add1" | "sub1" | "neg"
```

### Semántica de los paréntesis

|Sintaxis|Significado|
|---|---|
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

**Notas importantes:**

- Las comparaciones no se encadenan. `1 < 2 < 3` se evalúa como `(1 < 2) < 3`, es decir `True < 3`, lo que produce un error de tipos.
- `set` tiene la precedencia más baja; para usarlo dentro de una operación aritmética debe ir entre paréntesis: `1 + (set x -> 5)`.
- `if` es un operando y puede usarse dentro de operaciones: `10 + if (True) { 1 } else { 2 } * 3` → `13`.

---

## 6. Sistema de tipos

### Tipos primitivos

|Tipo LogicFusion|Tipo Racket|Literales|
|---|---|---|
|`int`|entero exacto (`integer?` y `exact?`)|`0`, `42`, `-7`|
|`float`|número real (`real?`)|`3.14`, `-0.5`|
|`string`|cadena (`string?`)|`"hola"`, `""`|
|`bool`|booleano (`boolean?`)|`True`, `False`|
|`void`|cualquier valor|—|

### Tipos compuestos

|Tipo LogicFusion|Predicado|Ejemplo|
|---|---|---|
|`list<T>`|`list?` con todos los elementos de tipo T|`list<int>`, `list<string>`|
|`vector<T>`|`vector-lf?` con todos los elementos de tipo T|`vector<float>`|
|`dict<K,V>`|`diccionario?` — claves de tipo K, valores de tipo V|`dict<string, int>`|
|`proc`|`procedimiento?` — clausura creada con `lambda`|—|
|`sat`|`instancia-sat?` — fórmula en forma normal conjuntiva|`FNC 2 ((1 or -2) and (-1 or 2))`|

La validación de `list<T>` y `vector<T>` verifica el tipo de cada elemento. `dict<K,V>` valida todas las claves y todos los valores. Las constantes declaradas con `const` no pueden ser reasignadas; intentar hacerlo con `set` produce un error en tiempo de ejecución.

### Coerción (`coercionar-tipo`)

- `float` ← cualquier número: `exact->inexact` (convierte `int` a `float` al declarar o asignar).
- `int` ← decimal: sin coerción automática; asignar `5.0` a un `int` falla en validación.
- `vector<float>` ← elementos `int`: cada elemento se convierte automáticamente.
- `vector<T>` con `make-vector(n)`: las casillas quedan sin inicializar hasta que el vector se liga a una variable tipada, momento en que se rellenan con el valor por defecto de T (`0`, `0.0`, `""`, `False`).
- `string`, `bool`, `void`, listas y diccionarios: sin cambio.

---

## 7. Estructura de un programa

Todo programa LogicFusion tiene exactamente dos bloques. El resultado del programa es el valor que retorna `main`, que **debe** definirse en `PROGRAM` como un procedimiento sin parámetros.

```
GLOBALS {
    $ Definiciones accesibles en todo el programa
    int base = 10;
    const float pi = 3.14159;
}
PROGRAM {
    proc main = lambda () { return pi * base * base; };
}
```

- El bloque `GLOBALS` se evalúa primero y construye el ambiente global.
- El bloque `PROGRAM` se evalúa en el ambiente extendido por `GLOBALS`.
- El intérprete busca `main` en el ambiente final, verifica que sea un `proc` y lo invoca sin argumentos.
- Si `main` no existe o no es un procedimiento, se lanza un error descriptivo.
- Los procedimientos definidos con `lambda` en un bloque ven a todos los definidos antes **y** después en ese mismo bloque (recursión y recursión mutua).

---

## 8. Expresiones y operandos

### Definición de variable y constante

```
tipo identificador = expresion;
const tipo identificador = expresion;
```

```
int x = 5 * 2;
const float PI = 3.14159;
string saludo = "hola" concat " mundo";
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

- **Alcance estático**: la clausura captura el ambiente donde se creó el `lambda`.
- **Paso por valor**: asignar un parámetro dentro del cuerpo no afecta la variable del invocador.
- **Recursión directa y mutua**: dentro de un bloque, los `lambda` se reapuntan al ambiente más reciente, por lo que `esPar` puede llamar a `esImpar` aunque esté definido después.
- **Orden superior**: un `proc` puede recibirse como parámetro o retornarse como valor.

### Asignación (`set`)

Modifica el valor de una variable ya definida. No funciona sobre constantes. Aplica coerción al nuevo valor.

```
set identificador -> expresion
```

Dentro de una operación requiere paréntesis: `int r = 1 + (set x -> 5);`

### BLOCK y LOCALS

`BLOCK` evalúa una secuencia de expresiones y retorna el valor de la última. `LOCALS` define variables locales visibles solo dentro de su cuerpo. Ambos requieren al menos una expresión.

```
$ BLOCK
BLOCK {
    expresion1;
    expresion2;
    expresionN;
}

$ LOCALS
int r = LOCALS {
    int temp = 5;
    int doble = temp * 2;
} {
    doble + 1;
};
```

---

## 9. Primitivas

### Primitivas binarias

|Operador|Tipos válidos|Resultado|
|---|---|---|
|`+` `-` `*`|`int`, `float`|`int` o `float`|
|`/`|`int`, `float`|`int` si ambos son `int`; `float` si alguno es `float`|
|`%`|`int`, `float`|`int` o `float`|
|`concat`|`string`|`string`|
|`>` `<` `>=` `<=` `==` `!=`|`int`, `float`, `bool`|`bool`|
|`and`|`bool` o número|`bool`|
|`or`|`bool` o número|`bool`|

**División:** `int / int` usa `quotient` (división entera, como en C); si alguno es `float`, convierte ambos y usa división real. Divisor `0` → error.

**`and` / `or`:** evalúan ambos operandos (sin cortocircuito); retornan `bool` usando `valor-verdad?` sobre cada operando.

### Primitivas unarias

|Operador|Tipos válidos|Resultado|Ejemplo|
|---|---|---|---|
|`longitud(e)`|`string`|`int` — número de caracteres|`longitud("hola")` → `4`|
|`add1(e)`|`int`, `float`|mismo tipo + 1|`add1(7)` → `8`|
|`sub1(e)`|`int`, `float`|mismo tipo − 1|`sub1(3.0)` → `2.0`|
|`neg(e)`|`bool`, `int`/`float`|`bool` — negación lógica|`neg(True)` → `False`, `neg(0)` → `True`|

---

## 10. Operaciones sobre listas

Las listas son listas enlazadas construidas recursivamente con `make-list` y `empty`, representadas directamente como listas nativas de Racket.

|Operación|Sintaxis|Descripción|
|---|---|---|
|Lista vacía|`empty`|Retorna `()`|
|¿vacía?|`empty?(lst)`|`True` si `lst` es vacía|
|Construir|`make-list(elem, lst)`|Agrega `elem` al frente de `lst`|
|¿es lista?|`list?(e)`|`True` si `e` es una lista|
|Cabeza|`head(lst)`|Primer elemento; error si vacía|
|Cola|`tail(lst)`|`lst` sin el primer elemento; error si vacía|
|Unir|`append(lst1, lst2)`|Concatena dos listas|
|Acceso|`ref-list(lst, pos)`|Elemento en la posición `pos` (desde 0)|
|Longitud|`length(lst)`|Número de elementos|

```
GLOBALS { }
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            list<int> nums = (1, 2, 3,);
        } {
            ref-list(nums, 1);  $ 2
        };
    };
}
```

---

## 11. Operaciones sobre vectores

Los vectores son arreglos de acceso aleatorio con tamaño dinámico. Se representan internamente como `vector-lf`, un tipo propio distinto de los vectores nativos de Racket, lo que evita confusión con estructuras internas del intérprete. Admiten modificación en su lugar mediante mutación directa.

|Operación|Sintaxis|Descripción|
|---|---|---|
|Literal|`[e1, e2, e3]`|Crea un vector con los elementos dados|
|Crear vacío|`make-vector(n)`|Crea un vector de `n` casillas inicializadas al valor por defecto de `T` al ligarlo|
|¿es vector?|`vector?(e)`|`True` si `e` es un vector|
|Acceder|`ref-vector(v, pos)`|Elemento en la posición `pos` (desde 0)|
|Modificar|`set-vector(id, pos, valor)`|Reemplaza el elemento en `pos`|
|Agregar|`append-vector(id, valor)`|Agrega `valor` al final|
|Insertar|`insert-val-vector(id, pos, valor)`|Inserta `valor` en `pos`; los siguientes se desplazan|
|Eliminar|`delete-val-vector(v, pos)`|Elimina el elemento en `pos`; los siguientes se desplazan|

`set-vector`, `append-vector` e `insert-val-vector` reciben el **identificador** de la variable (no la expresión) para validar el tipo declarado `vector<T>`. `delete-val-vector` recibe la expresión directamente porque no agrega valores nuevos.

```
GLOBALS { }
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            vector<int> v = [10, 20, 30];
        } {
            append-vector(v, 40);
            insert-val-vector(v, 0, 99);
            ref-vector(v, 2);  $ 20
        };
    };
}
```

---

## 12. Diccionarios

Un diccionario guarda una caja interna con dos campos paralelos: una lista de claves y un vector de valores (ambos en orden de inserción). Actualizar un valor existente usa `vector-set!`; agregar una clave nueva reemplaza ambos campos con versiones más largas.

|Operación|Sintaxis|Descripción|
|---|---|---|
|Literal|`{k1: v1, k2: v2}`|Crea un diccionario con pares clave:valor|
|Vacío|`create-dict()`|Diccionario sin entradas|
|¿es dict?|`dict?(e)`|`True` si `e` es un diccionario|
|Acceder|`ref-dict(d, clave)`|Valor asociado a `clave`; error si no existe|
|Claves|`keys(d)`|Lista de claves (en orden de inserción)|
|Valores|`values(d)`|Lista de valores (en orden de inserción)|
|Insertar/actualizar|`set-dict(id, clave, valor)`|Si `clave` existe, actualiza; si no, agrega|

`set-dict` recibe el **identificador** de la variable para validar el tipo declarado `dict<K,V>`: la clave debe ser de tipo K y el valor de tipo V. Con `dict<K,void>` no se valida el tipo del valor, lo que permite diccionarios heterogéneos.

Las claves en un literal no pueden repetirse; hacerlo lanza un error en tiempo de creación. La comparación de claves usa `valores-iguales?`.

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

---

## 13. Instancias SAT

Una instancia SAT representa una fórmula booleana en **Forma Normal Conjuntiva (FNC)**. Se declara con la sintaxis `FNC n (clausulas)`, donde `n` es el número de variables y cada cláusula es una disyunción de literales. Un literal positivo `k` representa la variable $x_k$; un literal negativo `-k` representa su negación $\neg x_k$.

```
sat formula = FNC 3 ((1 or -2) and (2 or 3) and (-1 or -3));
```

La primitiva `solve(e)` resuelve la instancia por búsqueda exhaustiva y retorna una lista con el estado (`satisfactible` o `insatisfactible`) y la asignación encontrada:

```
GLOBALS {
    sat formula = FNC 2 ((1 or -2) and (-1 or 2));
}
PROGRAM {
    proc main = lambda () {
        return solve(formula);
    };
}
$ Resultado: (satisfactible (#f #f))
```

```
GLOBALS {
    sat contradiccion = FNC 1 ((1) and (-1));
}
PROGRAM {
    proc main = lambda () {
        return solve(contradiccion);
    };
}
$ Resultado: (insatisfactible ())
```

---

## 14. Estructuras de control

### Condicional `if / else`

`if` es un **operando** y puede usarse dentro de operaciones. La condición puede ser `bool` o número (`0` es falso, cualquier otro número es verdadero).

```
if (expresion-condicion) { expresion-verdadera } else { expresion-falsa }
```

```
GLOBALS { int edad = 15; }
PROGRAM {
    proc main = lambda () {
        return if (edad < 13) {
            "Nino"
        } else {
            if (edad < 18) { "Adolescente" } else { "Adulto" }
        };
    };
}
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

Los valores de los `case` son expresiones arbitrarias evaluadas en orden. La comparación usa `valores-iguales?`.

### `while`

Ejecuta el cuerpo mientras la condición sea verdadera. Retorna el valor de la última iteración, o `False` si no hubo ninguna.

```
while (condicion) {
    expresion1;
    expresion2;
}
```

### `for`

Similar a `while` con inicialización y actualización en la cabecera.

```
for (inicializacion; condicion; actualizacion) {
    expresion1;
    expresion2;
}
```

### `print`

Muestra un valor por pantalla y lo retorna como resultado de la expresión.

```
print(expresion)
```

---

## 15. Procedimientos

Un procedimiento es un valor de tipo `proc` representado como clausura: guarda los tipos y nombres de sus parámetros, el cuerpo (una sola expresión) y el ambiente donde se creó (alcance estático).

### Recursión directa

```
proc factorial = lambda (int n) {
    return if (n <= 1) { 1 } else { n * factorial(n ~ 1) };
};
proc main = lambda () { return factorial(5); };  $ 120
```

### Recursión mutua

```
proc esPar   = lambda (int n) { return if (n == 0) { True }  else { esImpar(n ~ 1) }; };
proc esImpar = lambda (int n) { return if (n == 0) { False } else { esPar(n ~ 1) };   };
proc main    = lambda () { return esPar(4); };  $ True
```

### Orden superior

```
proc doble   = lambda (int x)         { return x * 2; };
proc aplicar = lambda (proc g, int x) { return g(x); };
proc main    = lambda () { return aplicar(doble, 7); };  $ 14
```

### Clausuras y paso por valor

```
proc sumador = lambda (int n) { return lambda (int x) { return x + n; }; };
proc mas5    = sumador(5);
proc main    = lambda () { return mas5(10); };  $ 15
```

```
proc cambiar = lambda (int x) { return BLOCK { set x -> 99; x; }; };
proc main    = lambda () {
    return BLOCK { cambiar(x); x; };  $ x global no cambia
};
```

---

## 16. Ambientes y referencias

El intérprete implementa un modelo de **paso por valor con mutación explícita** mediante referencias.

### Estructura del ambiente

Cada marco (`ambiente-extendido`) almacena cuatro vectores paralelos más el ambiente anterior:

|Campo|Tipo|Contenido|
|---|---|---|
|`tipos`|`vector`|Tipo declarado de cada variable|
|`simbolos`|`list`|Nombre de cada variable|
|`valores`|`vector`|Referencia mutable al valor actual|
|`es-const`|`vector`|`#t` si la variable es constante|
|`amb`|`Amb`|Ambiente anterior (cadena)|

Los marcos se encadenan: cada `ambiente-extendido` apunta al anterior, terminando en `ambiente-vacio`.

### Referencias

La mutación se implementa con el tipo `referencia`, que guarda la posición dentro del vector de valores y el vector mismo. Leer: `deref`. Mutar: `setref!`.

---

## 17. Referencia de procedimientos del intérprete

Notación: `Dom -> Cod`. Abreviaturas: `V` = valor, `N` = número, `B` = booleano, `S` = cadena, `L(X)` = lista de X, `E` = expresión (nodo del ASA), `Amb` = ambiente, `PB` = primitiva binaria, `PU` = primitiva unaria, `Ref` = referencia, `Proc` = procedimiento, `Sym` = símbolo, `T` = tipo, `Dic` = diccionario, `Vec` = vector.

|Procedimiento|Propósito|Firma|
|---|---|---|
|`evaluar-programa`|Punto de entrada; evalúa `GLOBALS`, luego `PROGRAM`, invoca `main`.|`Programa -> V`|
|`invocar-main`|Busca `main` en el ambiente final y lo invoca sin argumentos.|`Amb -> V`|
|`recorrer-lista-definicion`|Evalúa una lista de definiciones en orden extendiendo el ambiente.|`L(Def) × Amb -> Amb`|
|`recorrer-definiciones-bloque`|Bucle de `recorrer-lista-definicion`; reapunta clausuras tras cada definición.|`L(Def) × Amb × L(Par) -> Amb`|
|`reapuntar-clausuras`|Actualiza el ambiente de cada clausura pendiente al ambiente más reciente.|`L(Par) × Amb -> L(Par)`|
|`evaluar-definicion`|Evalúa, coerciona y valida; crea un marco nuevo.|`Def × Amb -> Amb`|
|`validar-tipo`|Verifica que un valor corresponda al tipo declarado.|`T × V -> B`|
|`coercionar-tipo`|Ajusta el valor al tipo declarado (`int`→`float`, casillas de vector).|`T × V -> V`|
|`evaluar-expresion`|Despacha entre asignación y expresión con operaciones.|`E × Amb -> V`|
|`evaluar-operando`|Despacha sobre la variante de operando.|`Operando × Amb -> V`|
|`evaluar-invocacion`|Resuelve el `proc` y aplica los argumentos evaluados.|`Sym × L(E) × Amb -> V`|
|`evaluar-cuerpo-secuencia`|Evalúa en orden; retorna el último valor.|`E × L(E) × Amb -> V`|
|`evaluar-primitiva-binaria`|Despacha sobre la primitiva binaria.|`PB × V × V -> V`|
|`evaluar-primitiva-unaria`|Despacha sobre la primitiva unaria.|`PU × V -> V`|
|`evaluar-secuencia`|Aplica seis niveles de precedencia en cascada.|`L(V) × L(PB) -> V`|
|`reducir-nivel`|Aplica las primitivas de un nivel de precedencia.|`L(V) × L(PB) × Pred -> (L(V) × L(PB))`|
|`evaluar-switch`|Recorre `case`s; retorna el cuerpo del primero que coincide o `default`.|`V × L(E) × L(E) × E × Amb -> V`|
|`aplicar-ambiente`|Busca y retorna el valor actual.|`Amb × Sym -> V`|
|`aplicar-asignacion`|Implementa `set id -> expr`.|`Sym × Amb × V -> V`|
|`aplicar-procedimiento`|Valida aridad y tipos; evalúa el cuerpo en un nuevo marco.|`Proc × L(V) × Sym -> V`|
|`construir-diccionario`|Crea un diccionario verificando claves únicas.|`L(V) × L(V) -> Dic`|
|`poner-en-diccionario!`|Actualiza o agrega un par clave-valor.|`Dic × V × V -> Dic`|
|`buscar-en-diccionario`|Retorna el valor de una clave o lanza error.|`Dic × V -> V`|
|`aplicar-set-dict`|Implementa `set-dict` con validación de tipos.|`Sym × Amb × V × V -> Dic`|
|`construir-vector-lf`|Crea un vector nuevo con los elementos dados.|`L(V) -> Vec`|
|`construir-vector-sin-inicializar`|Crea un vector de `n` casillas vacías (`make-vector`).|`N -> Vec`|
|`buscar-en-vector`|Retorna el elemento en `pos` o lanza error.|`Vec × N -> V`|
|`aplicar-set-vector`|Implementa `set-vector` con validación de tipo y posición.|`Sym × Amb × N × V -> Vec`|
|`aplicar-append-vector`|Implementa `append-vector` con validación de tipo.|`Sym × Amb × V -> Vec`|
|`aplicar-insert-vector`|Implementa `insert-val-vector` con validación de tipo y posición.|`Sym × Amb × N × V -> Vec`|
|`quitar-de-vector!`|Implementa `delete-val-vector`.|`Vec × N -> Vec`|
|`construir-instancia-sat`|Convierte cláusulas del ASA en listas de enteros y valida la instancia.|`N × L(Clausula) -> InstanciaSAT`|
|`resolver-sat`|Resuelve una instancia SAT por búsqueda exhaustiva.|`InstanciaSAT -> L(V)`|
|`ejecutar-while`|Evalúa el cuerpo mientras la condición sea verdadera.|`E × E × L(E) × Amb -> V`|
|`ejecutar-for`|Evalúa el cuerpo con inicialización y actualización en la cabecera.|`E × E × E × L(E) × Amb -> V`|
|`valor-verdad?`|Interpreta un valor como condición (`bool` o número).|`V -> B`|
|`valores-iguales?`|Igualdad usada por `switch` y diccionarios.|`V × V -> B`|
|`nombre-tipo-valor`|Nombre del tipo LogicFusion de un valor.|`V -> S`|
|`mostrar-valor`|Formatea un valor para mensajes de error.|`V -> V`|

---

## 18. Ejemplos de uso

### Variables y primitivas

```
--> GLOBALS { } PROGRAM { proc main = lambda () { return 2 + 3 * 4; }; }
14
--> GLOBALS { } PROGRAM { proc main = lambda () { return "hola" concat " mundo"; }; }
"hola mundo"
--> GLOBALS { } PROGRAM { proc main = lambda () { return True and False or True; }; }
#t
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

### Vectores

```
--> GLOBALS { } PROGRAM {
    proc main = lambda () {
        return LOCALS {
            vector<int> v = make-vector(3);
        } {
            set-vector(v, 0, 10);
            set-vector(v, 1, 20);
            set-vector(v, 2, 30);
            ref-vector(v, 1);
        };
    };
}
20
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

### SAT

```
--> GLOBALS {
    sat f = FNC 3 ((1 or 2) and (-1 or 3) and (-2 or -3));
}
PROGRAM {
    proc main = lambda () { return solve(f); };
}
(satisfactible (#f #t #f))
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

### Ciclos

```
--> GLOBALS { int suma = 0; int i = 1; }
PROGRAM {
    proc main = lambda () {
        return BLOCK {
            while (i <= 10) {
                set suma -> suma + i;
                set i -> i + 1;
            };
            suma;
        };
    };
}
55
```

### Errores comunes

```
$ Sin main
GLOBALS { } PROGRAM { }

$ Argumento de tipo incorrecto
proc sq = lambda (int x) { return x * x; };
proc main = lambda () { return sq("hola"); };

$ Comparación encadenada
proc main = lambda () { return 1 < 2 < 3; };

$ Constante inmutable
const int MAX = 100;
proc main = lambda () { return set MAX -> 200; };

$ Vector sin ligar a variable tipada
proc main = lambda () { return ref-vector(make-vector(3), 0); };
```

---

## 19. Limitaciones conocidas

- **Cortocircuito en `and` / `or`**: actualmente se evalúan ambos operandos. Una implementación correcta debería cortocircuitar como en la mayoría de los lenguajes.
- **`set-dict` y `set-vector` como operandos**: reciben el identificador de la variable, no una expresión arbitraria, lo que impide usarlos directamente sobre el resultado de otra expresión.
- **Tipos de retorno en `proc`**: no se anota ni valida el tipo de retorno de un procedimiento.
- **Representación de vectores en el REPL**: el REPL muestra la estructura interna `un-vector-lf` en lugar de una notación `[e1, e2, ...]`. Usar `elementos-vector->lista` desde Racket para inspeccionar el contenido.
- **Búsqueda SAT exhaustiva**: `solve` explora todas las $2^n$ asignaciones posibles. Para instancias grandes el tiempo de cómputo crece exponencialmente.
