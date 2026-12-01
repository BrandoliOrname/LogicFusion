# ==🟢Pregunta No. 1== 

```
% Integrantes - codigo

Jorge Luis Junior Lasprilla Prada - 2420662
Daniel Andres Micolta Gongora - 2422033
David Alejandro Garcia Grueso - 2438175
Brandon Alexis Franco Flor - 2435998

% Link del repositorio de GitHub
https://github.com/BrandoliOrname/LogicFusion
```
# ==🟢Pregunta No. 2==

## Muestre mediante **un solo ejemplo** que su **interpretador** es capaz de almacenar todos los siguientes valores denotados:

 - Enteros
 - Flotantes
 - empty -> para representar listas vacías
 - Cadenas de caracteres
 - Booleanos (true, false)
 - Procedimientos
 - Listas
 - Diccionarios
 - Vectores
 - Instancias SAT

Por ejemplo, puede escribir un programa que retorne una lista con los 10 elementos o también puede crear un programa con 10 variables donde se evidencien los valores denotados. 

**Evaluación**: Se asignará el 100% de los puntos si se entrega **1 solo programa** que retorne la lista o almacene los 10 valores en variables (el programa debe funcionar en el interpretador). Cualquier otro caso o si se entrega más de 1 programa, se asignarán máximo hasta 50% de los puntos con un valor de 5% por cada programa **que funcione y que demuestre** que se maneja un tipo de dato particular.

**Recuerde: Los ejercicios en este formulario que no cuenten con una correcta indentación o espaciado NO serán evaluados. Esto incluye aquellos escritos en una sola línea o sin estructura adecuada. Aunque el código pueda funcionar, este tipo de presentación es una mala práctica, dificulta su revisión y retrasa el proceso de calificación. Por favor, asegúrese de organizar el código de manera legible y estructurada.**

### Respuesta

``` logic-fusion
GLOBALS {
    int numero           = 10;
    float decimal        = 5.25;
    string nombre        = "LogicFusion";
    list<int> listaVacia = empty;
    bool activo          = True;
    proc cuadrado        = lambda (int x) { return x * x; };
    list<int> numeros    = (1, 2, 3);
    vector<int> numeros-v = [10, 20, 30];
    dict<string, int> edades = {"Juan": 25, "Ana": 30};
    sat formula = FNC 2 ((1 or -2) and (-1 or 2));
}
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            int cuadradoDe4 = cuadrado(4);
        } {
            (numero, decimal, nombre, listaVacia, activo,
             cuadradoDe4, numeros,
             ref-vector(numeros-v, 2),
             ref-dict(edades, "Juan"),
             solve(formula));
        };
    };
}
(10 5.25 "LogicFusion" () #t 16 (1 2 3) 30 25 (satisfactible (#f #f)))
```

# ==🟢Pregunta No. 3==

Muestre mediante un solo ejemplo que su **interpretador** es capaz de manejar variables actualizables o mutables.  El ejemplo deberá contener una variable X con algún valor inicial, luego se debe evidenciar que la variable cambia de valor con alguna instrucción tipo **set o similar**. No es válido un ejemplo donde a través de ambientes se creen variables con el mismo nombre y con distintos valores, es necesario evidenciar la instrucción para modificación de la variable.  

**Evaluación**: Se asignará el 100% de los puntos si se entrega 1 solo programa que retorne una variable con un valor inicial y que es modificada utilizando una instrucción para dicho propósito. Cualquier otro caso o si se entrega más de 1 programa, se asignará 0% de los puntos.

**Nota:** dependiendo de la implementación en el interpretador, es posible que el programa retorne el valor de la variable o algún valor de éxito al ejecutar la instrucción de seteo. Ambas opciones son válidas.

### Respuesta

``` logic-fusion
GLOBALS {
	int x = 5;
}
PROGRAM {
	proc main = lambda () {
		return BLOCK {
			set x -> 10;
			x;
		};
	};
}
10
```

# ==🟢Pregunta No. 4==

Muestre mediante dos ejemplos que su **interpretador** es capaz de crear variables de asignación única (constantes):

- Un programa debe permitir crear una constante con algún valor asignado y retornar su valor
- Un programa debe permitir crear una constante con algún valor asignado y retornar un error al tratar de modificar su valor a través de la instrucción para modificación de variables de su lenguaje

**Evaluación**: Se asignará el 100% de los puntos sólo si se entregan los dos programas especificados.  Cualquier otro caso, donde no se logre mostrar el soporte para constantes (i.e., variables inmutables), se asignarán 0 pts.

### Respuesta

```logic-fusion
$ Crear constante e imprime el valor
GLOBALS {
	const int documento = 12345678;
}
PROGRAM {
	proc main = lambda () { return documento; };
}
12345678

$ Crear constante y cambia el valor
GLOBALS {
	const int salario = 1750000;
}
PROGRAM {
	proc main = lambda () {
		return BLOCK {
			set salario -> 1600000;
			salario;
		};
	};
}
aplicar-asignacion: No se puede cambiar la constante salario
```

# ==🟢Pregunta No. 5==

Muestre mediante un solo ejemplo que su **interpretador** tiene la capacidad de procesar las siguientes Primitivas aritméticas:  +, −, ∗, %, /, para:

- Enteros (aprox. 10% de los puntos por cada primitiva )
- Flotantes (aprox. 10%  de los puntos por cada primitiva)

Debe escribir un solo programa en su lenguaje de programación donde se evidencie la utilización de las **primitivas para enteros, flotantes.**

**Evaluación**: Se asignará el 100% de los puntos si se entrega **1 solo programa** que funcione en el interpretador y que evidencie el uso de las primitivas. Deben pensar como hacerlo en 1 solo programa .  Cualquier otro caso o si se entrega más de 1 programa, se asignarán máximo hasta 50% de los pts, es decir, la mitad del total de los puntos.

**Recuerde: Los ejercicios en este formulario que no cuenten con una correcta indentación o espaciado NO serán evaluados. Esto incluye aquellos escritos en una sola línea o sin estructura adecuada. Aunque el código pueda funcionar, este tipo de presentación es una mala práctica, dificulta su revisión y retrasa el proceso de calificación. Por favor, asegúrese de organizar el código de manera legible y estructurada.**

### Respuesta

```logic-fusion
$ Primera lista: primitivas con enteros. Segunda lista: con flotantes.
GLOBALS {
    int a = 17;
    int b = 5;
    float x = 10.5;
    float y = 4.0;
}
PROGRAM {
    proc main = lambda () {
        return ((a + b, a ~ b, a * b, a / b, a % b),
                (x + y, x ~ y, x * y, x / y, x % y));
    };
}
((22 12 85 3 2) (14.5 6.5 42.0 2.625 2.5))
```

# ==🟢Pregunta No. 6==
Muestre mediante **un solo programa** que su **interpretador** tiene la capacidad de procesar las siguientes Primitivas booleanas:  (<, >, <=, >=, ='=, !=) para int, float y (and, or, not) para booleanos.

Debe escribir un solo programa en su lenguaje de programación donde se evidencie la utilización de las 9 primitivas (aproximadamente 11.11% del total de los puntos por cada una).

**Evaluación**: Se asignará el 100% de los puntos si se entrega **1 solo programa** que funcione en el interpretador y que evidencie el uso de las 9 primitivas, deben pensar como hacerlo en 1 solo programa (cada primitiva tiene un valor de 11.11% del total). Cualquier otro caso o si se entrega más de 1 programa, se asignarán máximo hasta el 50% de los puntos por cada programa que demuestre que cada primitiva funciona.

### Respuesta

```logic-fusion
$ Comparaciones con int, comparaciones con float y operadores logicos (neg es not)
GLOBALS {
    int a = 10;
    int b = 15;
    float x = 2.5;
    float y = 7.0;
}
PROGRAM {
    proc main = lambda () {
        return ((a < b, a > b, a <= b, a >= b, a == b, a != b),
                (x < y, x > y, x <= y, x >= y, x == y, x != y),
                (True and False, True or False, neg(True)));
    };
}
((#t #f #t #f #f #t) (#t #f #t #f #f #t) (#f #t #f))
```

# ==🟢Pregunta No. 7==

Muestre mediante un solo ejemplo que su **interpretador** tiene la capacidad de procesar las Primitivas (longitud, concatenar) para cadenas.  

Debe escribir un solo programa en su lenguaje de programación donde se evidencie la utilización de las 2 primitivas.

**Evaluación**: Se asignará el 100% de los puntos si se entrega **1 solo programa** que funcione en el interpretador y que evidencie el uso de las 2 primitivas, deben pensar como hacerlo en 1 solo programa (cada primitiva tiene un valor del 50% de los pts). Cualquier otro caso o si se entrega más de 1 programa no se asignarán puntos.

### Respuesta

```logic-fusion
GLOBALS {
	string saludo = "Hola";
	string nombre = "Oswaldo";
}
PROGRAM {
	string saludar = saludo concat " " concat nombre;
	int caracteres = longitud(saludar);
	proc main = lambda () { return (saludar, caracteres); };
}
("Hola Oswaldo" 12)
```

# ==🟢Pregunta No. 8==

Demuestre que su **interpretador** es útil para programar. 

Elabore una función en su lenguaje de programación que reciba una lista de enteros L y retorne un registro (o diccionario) con dos claves: "valores" y "factoriales". La clave "valores" debe tener asociada una lista con los mismos valores de L y la clave "factoriales" debe tener asociada un vector con el factorial de cada valor de la lista L.  Las funciones auxiliares (si las requiere) se pueden desarrollar utilizando los ciclos de repetición del lenguaje o recursión.

Puede crear las funciones auxiliares que requiera

**Evaluación**: Se asignará el 100% de los puntos si el programa cumple con los requerimientos. De lo contrario:  
- Si sólo retorna la lista con los factoriales se asignará el 20% de los puntos  
- Si sólo retorna el registro con la lista de valores se asignaran 30% de los puntos  
- Si sólo retorna el registro con el vector de factoriales se asignaran 40% de los puntos

### Respuesta

```logic-fusion
GLOBALS {
  $ Calcula el factorial de un numero entero n >= 0
  proc factorial = lambda (int n) {
    return if (n <= 1) { 1 } else { n * factorial(n ~ 1) };
  };
  
  $ Recorre la lista y llena el vector con el factorial de cada elemento
  proc llenar-factoriales = lambda (list<int> lst, vector<int> vec) {
    return if (neg(empty?(lst))) {
      BLOCK {
        append-vector(vec, factorial(head(lst)));
        llenar-factoriales(tail(lst), vec);
      }
    } else {
      vec
    };
  };

  $ Funcion principal del ejercicio
  proc registroFactorial = lambda (list<int> L) {
    return LOCALS {
      vector<int> vFactoriales = make-vector(0);
      dict<string, void> resultado = create-dict();
    } {
      llenar-factoriales(L, vFactoriales);
      set-dict(resultado, "valores", L);
      set-dict(resultado, "factoriales", vFactoriales);
      resultado;
    };
  };

}
PROGRAM {
  proc main = lambda () {
    return registroFactorial((1, 2, 3, 4, 7, 9));
  };
}
#(struct:un-diccionario #(("valores" "factoriales") #((1 2 3 4 7 9) #(struct:un-vector-lf #(#(1 2 6 24 5040 362880))))))
```

# ==🟢Pregunta No. 9==

Demuestre que su **interpretador** es útil para programar. 

Elabore la función "map" en su lenguaje de programación. La función "map" recibe una lista L y una función unaria F. "map" debe retornar una lista donde se le ha aplicado la función F a cada elemento de la lista L (utilice las funciones auxiliares necesarias). **La implementación debe hacerse a través de recursión.** 

**Evaluación**: Se asignará el 100% de los puntos si el programa cumple con los requerimientos. En cualquier otro caso se asignarán 0pts.

### Respuesta

``` logic-fusion
GLOBALS {
    $ map recibe la lista L y la funcion unaria F
    proc map = lambda (list<int> L, proc F) {
        return if (empty?(L)) {
            empty
        } else {
            make-list(F(head(L)), map(tail(L), F))
        };
    };
}
PROGRAM {
    proc cuadrado = lambda (int x) { return x * x; };
    proc main = lambda () {
        return map((1, 2, 3, 4), cuadrado);
    };
}
(1 4 9 16)
```

# ==🟢Pregunta No. 10==

Mediante 2 ejemplos muestre que su **interpretador** tiene la capacidad de utilizar ciclos de repetición. Para esto, escriba dos programas independientes en su lenguaje de programación (uno con **while** y otro con **for**) que:

a) contenga un ciclo de repetición **"for"** que itere sobre una **lista** con valores de 1 a 5 y construya una **lista** con los valores recíprocos de cada elemento de la lista origina (i.e., 1/x). En cada iteración se deberá mostrar el valor de la **lista** original y su recíproco calculado en la **lista** resultante. Finalizado el ciclo **for**, se deberá imprimir o retornar la lista que se ha construido.

b) contenga un ciclo de repetición **"while"** que itere de 1 a 5 e invoque al procedimiento "esPar?" con la variable del ciclo que utiliza (i.e., false,true,false,true,false). El programa podrá retornar ya sea una lista o imprimir los valores en pantalla.

**Evaluación**: Se asignará el 100% de los puntos por ambos programas si funcionan y cumplen con los requerimientos (i.e., 50% para el programa con for y 50% para el programa con while).

### Respuesta 

``` logic-fusion
$ a. for: recorre la lista original y en cada iteracion imprime
$    la lista original y la lista de reciprocos construida hasta ese momento
GLOBALS { }
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            list<int> original = (1, 2, 3, 4, 5);
            list<float> reciprocos = empty;
            int i = 0;
        } {
            for (set i -> 0; i < length(original); set i -> i + 1) {
                set reciprocos -> append(reciprocos, (1.0 / ref-list(original, i),));
                print((original, reciprocos));
            };
            reciprocos;
        };
    };
}
((1 2 3 4 5) (1.0))
((1 2 3 4 5) (1.0 0.5))
((1 2 3 4 5) (1.0 0.5 0.3333333333333333))
((1 2 3 4 5) (1.0 0.5 0.3333333333333333 0.25))
((1 2 3 4 5) (1.0 0.5 0.3333333333333333 0.25 0.2))
(1.0 0.5 0.3333333333333333 0.25 0.2)

$ b. while: itera de 1 a 5 e invoca esPar? con la variable del ciclo
GLOBALS {
    proc esPar? = lambda (int n) {
        return n % 2 == 0;
    };
}
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            int i = 1;
            list<bool> resultados = empty;
        } {
            while (i <= 5) {
                set resultados -> append(resultados, (esPar?(i),));
                set i -> i + 1;
            };
            resultados;
        };
    };
}
(#f #t #f #t #f)
```

# ==🟢Pregunta No. 11==

Muestre mediante programas que su **interpretador**  tiene la capacidad de manejar tipos, para esto deberá proveer varios programas:

**Programa 1 (20% pts):**  Muestre mediante un solo ejemplo que su interpretador tiene la capacidad de generar algún error de tipo **int!= bool** validado desde su interpretador y no por racket. En caso que su interpretador no incluya errores de este tipo, debe explicar las razones técnicas de dicha decisión.

**Programa 2 **(20% pts)**:**  Muestre mediante un solo ejemplo que su interpretador tiene la capacidad de generar algún error de tipo **string!= float** validado desde su interpretador y no por racket. En caso que su interpretador no incluya errores de este tipo, debe explicar las razones técnicas de dicha decisión.  

**Programa 3 **(20% pts)**:**  Muestre mediante un solo ejemplo que su interpretador tiene la capacidad de generar algún error de tipo **list != vector** o **list != dict** validado desde su interpretador y no por racket. En caso que su interpretador no incluya errores de este tipo, debe explicar las razones técnicas de dicha decisión.

**Programa 4 **(20% pts)**:**  Muestre mediante un solo ejemplo que su interpretador tiene la capacidad de generar algún otro error de tipo. Por ejemplo, la validación de los tipos de datos internos de una lista o de un vector o de un diccionario.

**Programa 5 (20% pts):**  Muestre mediante un solo ejemplo que su interpretador no genera errores de tipo para variables "void".

Usted podrá sumar el 100% de los puntos si incluye los cinco programas o si la justificación de la ausencia de la validación de alguno(s) de los tipos es válida.

### Respuesta 

``` logic-fusion
$ Programa 1 int != bool: error al crear la variable
GLOBALS {
    int numero = True;
}
PROGRAM {
    proc main = lambda () { return numero; };
}
evaluar-definicion: La variable numero es de tipo #(struct:tipo-simple #(struct:entero-tipo)) y recibio #t

$ Programa 2 string != float: error al asignar con set
GLOBALS {
    float precio = 10.5;
}
PROGRAM {
    proc main = lambda () {
        return BLOCK {
            set precio -> "diez";
            precio;
        };
    };
}
aplicar-asignacion: La variable precio es de tipo #(struct:tipo-simple #(struct:decimal-tipo)) y no se puede cambiar a "diez"

$ Programa 3 list != vector: error al crear la variable
GLOBALS {
    list<int> numeros = [1, 2, 3];
}
PROGRAM {
    proc main = lambda () { return numeros; };
}
evaluar-definicion: La variable numeros es de tipo #(struct:tipo-complejo #(struct:lista-tipo #(struct:entero-tipo))) y recibio #(struct:un-vector-lf #(#(1 2 3)))

$ Programa 4 - Validacion de tipos de los elementos internos de una lista
GLOBALS {
    list<int> numeros = (1, 2, 3.5, "Hola");
}
PROGRAM {
    proc main = lambda () { return numeros; };
}
evaluar-definicion: La variable numeros es de tipo #(struct:tipo-complejo #(struct:lista-tipo #(struct:entero-tipo))) y recibio (1 2 3.5 "Hola")

$ Programa 5 - void acepta cualquier valor y la variable puede cambiar de tipo con set
GLOBALS {
    void dato = 10;
    list<void> mezcla = (1, 2.5, "Hola", True);
}
PROGRAM {
    proc main = lambda () {
        return BLOCK {
            set dato -> "ahora soy string";
            set dato -> (1, 2);
            (dato, mezcla);
        };
    };
}
((1 2) (1 2.5 "Hola" #t))
```

# ==🟢Pregunta No. 12==

Demuestre que su **interpretador** es útil para programar.   

Aunque el interpretador NO implementa el paradigma orientado a objetos, mediante 1 programa muestre que su **interpretador** tiene la capacidad de **SIMULAR objetos a través de funciones con estado (utilice funciones de despacho como se mostró en clase y haga uso de un Switch).** Esto se logra a través del uso de los paradigmas funcional e imperativo como se estudió en clase. Para esto, debe implementar una representación de las clases que se muestran en la imagen bajo el paradigma funcional utilizando estados locales a las funciones:

![[POO.png.png]]

La evaluación se realizará asÍ:

- **100% de los puntos:** si entrega una representación que permita "crear objetos" o funciones con estado que representen una "moto", que a su vez tienen acceso a otra función con estado que representan un vehículo simulando así la herencia. **La implementación deberá evidenciar la creación de 3 motos con diferentes cilindradas, marcas y modelos. Debe implementar las funciones setter y getter para cada "atributo".**

- **50% de los puntos:** si no logra representar la herencia pero logra "crear objetos" o funciones con estado que representen una "moto" con los atributos del vehículo. **La implementación deberá evidenciar la creación de 3 motos con diferentes cilindradas, marcas y modelos. Debe implementar las funciones setter y getter para cada "atributo".**

- **Cualquier otra representación diferente a funciones con estado se le asignarán 0 pts.**
### Respuesta 

`Vehiculo` y `Moto` guardan su estado en variables locales (`LOCALS`) y retornan su función `dispatch`, que con un `switch` decide qué método retornar según el mensaje. `Moto` crea internamente un `Vehiculo` y, en el `default` de su `switch`, le delega los mensajes que no conoce (herencia). Como la gramática solo permite invocar identificadores (`f(x)`, no `f(x)()`), los métodos retornados se invocan con los auxiliares `llamar` y `llamar-con`.

``` logic-fusion
GLOBALS {
    $ Clase padre: Vehiculo con los atributos marca y modelo
    proc Vehiculo = lambda (string m, string mo) {
        return LOCALS {
            string marca  = m;
            string modelo = mo;
            proc getMarca  = lambda () { return marca; };
            proc getModelo = lambda () { return modelo; };
            proc setMarca  = lambda (string nueva) { return set marca -> nueva; };
            proc setModelo = lambda (string nuevo) { return set modelo -> nuevo; };
            proc dispatch  = lambda (string mensaje) {
                return switch (mensaje) {
                    case "getMarca"  : { getMarca }
                    case "getModelo" : { getModelo }
                    case "setMarca"  : { setMarca }
                    case "setModelo" : { setModelo }
                    default : { "la funcion no existe" }
                };
            };
        } {
            dispatch;
        };
    };

    $ Clase hija: Moto agrega cilindrada y hereda de Vehiculo
    proc Moto = lambda (string m, string mo, int c) {
        return LOCALS {
            proc vehiculo   = Vehiculo(m, mo);
            int cilindrada  = c;
            proc getCilindrada = lambda () { return cilindrada; };
            proc setCilindrada = lambda (int nueva) { return set cilindrada -> nueva; };
            proc dispatch = lambda (string mensaje) {
                return switch (mensaje) {
                    case "getCilindrada" : { getCilindrada }
                    case "setCilindrada" : { setCilindrada }
                    default : { vehiculo(mensaje) }
                };
            };
        } {
            dispatch;
        };
    };

    $ Auxiliares para invocar el metodo que retorna el dispatch
    proc llamar     = lambda (proc metodo) { return metodo(); };
    proc llamar-con = lambda (proc metodo, void valor) { return metodo(valor); };

    $ Retorna los atributos de una moto usando sus getters
    proc describir = lambda (proc moto) {
        return (llamar(moto("getMarca")),
                llamar(moto("getModelo")),
                llamar(moto("getCilindrada")));
    };
}
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            proc moto1 = Moto("Yamaha", "MT-03", 321);
            proc moto2 = Moto("Honda", "CB190R", 184);
            proc moto3 = Moto("Suzuki", "GSX-S750", 749);
        } {
            print((describir(moto1), describir(moto2), describir(moto3)));
            llamar-con(moto1("setMarca"), "Kawasaki");
            llamar-con(moto1("setModelo"), "Z400");
            llamar-con(moto1("setCilindrada"), 399);
            (describir(moto1), describir(moto2), describir(moto3));
        };
    };
}
((Yamaha MT-03 321) (Honda CB190R 184) (Suzuki GSX-S750 749))
(("Kawasaki" "Z400" 399) ("Honda" "CB190R" 184) ("Suzuki" "GSX-S750" 749))
```
# ==🟢Pregunta No. 13==


Mediante 1 programa muestre que su **interpretador** tiene la capacidad de dar soporte a instancias SAT. El programa debe contener dos variables con la representación de los siguientes problemas:

a) (x∨x∨x)∧(¬x∨¬x∨¬x)

b) (x ∨ y) ∧ (¬x ∨ ¬y)

El programa podrá retornar ya sea una lista o un vector o imprimir los valores de las dos soluciones en pantalla.

**Evaluación**: Se asignarán el 100% de los puntos por el programa si funciona y cumple con los requerimientos.
### Respuesta 

``` logic-fusion
GLOBALS { }
PROGRAM {
    proc main = lambda () {
        return LOCALS {
            sat a = FNC 1 ((1 or 1 or 1) and (-1 or -1 or -1));
            sat b = FNC 2 ((1 or 2) and (-1 or -2));
        } {
            (solve(a), solve(b));
        };
    };
}
((insatisfactible ()) (satisfactible (#f #t)))
```
