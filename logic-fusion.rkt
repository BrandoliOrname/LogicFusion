#lang eopl
(require racket/string)

(define scanner-spec-logicfusion
  '((espacio-blanco (whitespace) skip)
    (comentario ("$" (arbno (not #\newline))) skip)
    (decimal-positivo (digit (arbno digit) "." digit (arbno digit)) number)
    (decimal-negativo ("-" digit (arbno digit) "." digit (arbno digit)) number)
    (entero-positivo (digit (arbno digit)) number)
    (entero-negativo ("-" digit (arbno digit)) number)
    (identificador (letter (arbno (or letter digit "?" (concat "-" (or letter digit))))) symbol)
    (texto ("\"" (arbno (not #\")) "\"") string)
    ))

(define gramatica-logicfusion
  '((programa ("GLOBALS" "{" (arbno definicion) "}"
              "PROGRAM" "{" (arbno definicion) "}")
             un-programa)

    (definicion (tipo identificador "=" expresion ";") variable-definicion)
    (definicion ("const" tipo identificador "=" expresion ";") constante-definicion)

    (tipo (tipo-primitivo) tipo-simple)
    (tipo (tipo-compuesto) tipo-complejo)

    (tipo-primitivo ("int") entero-tipo)
    (tipo-primitivo ("float") decimal-tipo)
    (tipo-primitivo ("string") cadena-tipo)
    (tipo-primitivo ("bool") booleano-tipo)
    (tipo-primitivo ("void") void-tipo)

    (tipo-compuesto ("sat") sat-tipo)
    (tipo-compuesto ("proc") proc-tipo)
    (tipo-compuesto ("list" "<" tipo-primitivo ">") lista-tipo)
    (tipo-compuesto ("vector" "<" tipo-primitivo ">") vector-tipo)
    (tipo-compuesto ("dict" "<" tipo-primitivo "," tipo-primitivo ">") diccionario-tipo)

    (operando ("(" contenido-parentesis ")") operando-parentesis)
    (contenido-parentesis () contenido-vacio)
    (contenido-parentesis (expresion resto-parentesis) contenido-no-vacio)
    (resto-parentesis () agrupacion)
    (resto-parentesis ("," (separated-list expresion ",")) elementos-lista)

    (dato-primitivo (entero-negativo) numero-lit)
    (dato-primitivo (entero-positivo) numero-lit)
    (dato-primitivo (decimal-negativo) numero-lit)
    (dato-primitivo (decimal-positivo) numero-lit)
    (dato-primitivo (texto) cadena-lit)
    (dato-primitivo ("True") true-lit)
    (dato-primitivo ("False") false-lit)

    (operando (identificador resto-identificador) operando-identificador)
    (resto-identificador () acceso-variable)
    (resto-identificador ("(" (separated-list expresion ",") ")") invocacion)

    (operando ("lambda" "(" (separated-list tipo identificador ",") ")"
               "{" "return" expresion ";" "}")
              operando-lambda)

    (operando ("empty") lista-vacia)
    (operando ("empty?" "(" expresion ")") vacio-predicado)
    (operando ("make-list" "(" expresion "," expresion ")") crear-lista)
    (operando ("list?" "(" expresion ")") lista-predicado)
    (operando ("head" "(" expresion ")") cabeza-lista)
    (operando ("tail" "(" expresion ")") cola-lista)
    (operando ("append" "(" expresion "," expresion ")") concatenar-listas)
    (operando ("ref-list" "(" expresion "," expresion ")") referencia-lista)
    (operando ("length" "(" expresion ")") longitud-lista)

    (operando ("{" (separated-list expresion ":" expresion ",") "}") diccionario-literal)
    (operando ("create-dict" "(" ")") diccionario-vacio)
    (operando ("dict?" "(" expresion ")") diccionario-predicado)
    (operando ("ref-dict" "(" expresion "," expresion ")") referencia-diccionario)
    (operando ("keys" "(" expresion ")") claves-diccionario)
    (operando ("values" "(" expresion ")") valores-diccionario)
    (operando ("set-dict" "(" identificador "," expresion "," expresion ")") modificar-diccionario)

    (operando ("[" (separated-list expresion ",") "]") vector-literal)
    (operando ("make-vector" "(" expresion ")") crear-vector)
    (operando ("vector?" "(" expresion ")") vector-predicado)
    (operando ("ref-vector" "(" expresion "," expresion ")") referencia-vector)
    (operando ("set-vector" "(" identificador "," expresion "," expresion ")") modificar-vector)
    (operando ("append-vector" "(" identificador "," expresion ")") agregar-vector)
    (operando ("insert-val-vector" "(" identificador "," expresion "," expresion ")") insertar-vector)
    (operando ("delete-val-vector" "(" expresion "," expresion ")") eliminar-vector)

    (operando ("FNC" entero-positivo "(" clausula-sat (arbno "and" clausula-sat) ")")
              sat-instancia)
    (clausula-sat ("(" literal-sat (arbno "or" literal-sat) ")") una-clausula)
    (literal-sat (entero-positivo) literal-positivo)
    (literal-sat (entero-negativo) literal-negativo)
    (operando ("solve" "(" expresion ")") sat-resolver)

    (operando ("while" "(" expresion ")" "{" expresion ";" (arbno expresion ";") "}") ciclo-while)
    (operando ("for" "(" expresion ";" expresion ";" expresion ")" "{" expresion ";" (arbno expresion ";") "}") ciclo-for)

    (operando ("print" "(" expresion ")") imprimir-expresion)

    (expresion ("set" identificador "->" expresion) asignar-expresion)

    (operando ("if" "(" expresion ")" "{" expresion "}"
               "else" "{" expresion "}") operando-condicional)

    (operando ("switch" "(" expresion ")" "{"
               (arbno "case" expresion ":" "{" expresion "}")
               "default" ":" "{" expresion "}" "}")
              operando-switch)

    (operando ("BLOCK" "{" expresion ";" (arbno expresion ";") "}")
              bloque-expresion)
    (operando ("LOCALS" "{" definicion (arbno definicion) "}"
               "{" expresion ";" (arbno expresion ";") "}")
              locales-expresion)

    (expresion (operando (arbno continuacion-operacion)) expresion-operaciones)
    (continuacion-operacion (primitiva-binaria operando) una-operacion)
    (operando (dato-primitivo) operando-primitivo)
    (operando (primitiva-unaria "(" expresion ")") primitiva-unaria-expresion)

    (primitiva-binaria ("+") suma)
    (primitiva-binaria ("~") resta)
    (primitiva-binaria ("/") division)
    (primitiva-binaria ("*") multiplicacion)
    (primitiva-binaria ("%") modulo)
    (primitiva-binaria ("concat") concat)
    (primitiva-binaria (">") mayor)
    (primitiva-binaria ("<") menor)
    (primitiva-binaria (">=") mayor-igual)
    (primitiva-binaria ("<=") menor-igual)
    (primitiva-binaria ("!=") diferente)
    (primitiva-binaria ("==") igual)
    (primitiva-binaria ("or") disyuncion)
    (primitiva-binaria ("and") conjuncion)

    (primitiva-unaria ("longitud") longitud)
    (primitiva-unaria ("add1") add1)
    (primitiva-unaria ("sub1") sub1)
    (primitiva-unaria ("neg") negacion-booleana)
    ))

(sllgen:make-define-datatypes scanner-spec-logicfusion gramatica-logicfusion)
(define show-the-datatypes (lambda () (sllgen:list-define-datatypes scanner-spec-logicfusion gramatica-logicfusion)))

(define scan&parse
  (sllgen:make-string-parser scanner-spec-logicfusion gramatica-logicfusion))

(define just-scan
  (sllgen:make-string-scanner scanner-spec-logicfusion gramatica-logicfusion))

(define evaluar-programa
  (lambda (pgm)
    (cases programa pgm
      (un-programa (global-defs program-defs)
        (let* ((ambiente-globales (recorrer-lista-definicion global-defs (ambiente-vacio)))
               (ambiente-final   (recorrer-lista-definicion program-defs ambiente-globales)))
          (invocar-main ambiente-final))))))

(define invocar-main
  (lambda (amb)
    (if (existe-ligadura? amb 'main)
        (let ((main (aplicar-ambiente amb 'main)))
          (if (procedimiento? main)
              (aplicar-procedimiento main '() 'main)
              (eopl:error 'evaluar-programa
                          "main debe ser un procedimiento, es un ~a (~a)"
                          (nombre-tipo-valor main) (mostrar-valor main))))
        (eopl:error 'evaluar-programa
                    "El programa no tiene un procedimiento main. Definelo asi: proc main = lambda () { return ...; };"))))

(define obtener-ultimo-valor
  (lambda (amb)
    (cases ambiente amb
      (ambiente-vacio ()
        (eopl:error 'obtener-ultimo-valor "ambiente vacio"))
      (ambiente-extendido (tipos simbolos valores es-const amb-anterior)
        (deref (a-ref 0 valores))))))

(define recorrer-lista-definicion
  (lambda (defs amb)
    (recorrer-definiciones-bloque defs amb '())))

(define recorrer-definiciones-bloque
  (lambda (defs amb pendientes)
    (if (null? defs)
        amb
        (let* ((nuevo (evaluar-definicion (car defs) amb))
               (pendientes-con-nueva
                (if (definicion-lambda? (car defs))
                    (let ((valores (valores-eslabon nuevo)))
                      (cons (cons valores (vector-ref valores 0)) pendientes))
                    pendientes)))
          (recorrer-definiciones-bloque (cdr defs)
                                        nuevo
                                        (reapuntar-clausuras pendientes-con-nueva nuevo))))))

(define reapuntar-clausuras
  (lambda (pendientes amb)
    (if (null? pendientes)
        '()
        (let ((valores  (car (car pendientes)))
              (anterior (cdr (car pendientes))))
          (if (eq? (vector-ref valores 0) anterior)
              (let ((nueva (cambiar-ambiente-clausura anterior amb)))
                (begin
                  (vector-set! valores 0 nueva)
                  (cons (cons valores nueva)
                        (reapuntar-clausuras (cdr pendientes) amb))))
              (reapuntar-clausuras (cdr pendientes) amb))))))

(define definicion-lambda?
  (lambda (def)
    (cases definicion def
      (variable-definicion  (tipo identificador expresion) (es-lambda? expresion))
      (constante-definicion (tipo identificador expresion) (es-lambda? expresion)))))

(define valores-eslabon
  (lambda (amb)
    (cases ambiente amb
      (ambiente-vacio ()
        (eopl:error 'valores-eslabon "ambiente vacio"))
      (ambiente-extendido (tipos simbolos valores es-const amb-anterior)
        valores))))

(define evaluar-definicion
  (lambda (def ambiente)
    (cases definicion def
      (variable-definicion (tipo identificador expresion)
        (let* ((valor-sin-procesar (evaluar-expresion expresion ambiente))
               (valor-inicial      (coercionar-tipo tipo valor-sin-procesar)))
          (if (validar-tipo tipo valor-inicial)
              (extender-ambiente-definicion tipo identificador valor-inicial #f ambiente)
              (eopl:error 'evaluar-definicion
                          "La variable ~s es de tipo ~s y recibio ~s"
                          identificador tipo valor-inicial))))
      (constante-definicion (tipo identificador expresion)
        (let ((valor-constante (coercionar-tipo tipo (evaluar-expresion expresion ambiente))))
          (if (validar-tipo tipo valor-constante)
              (extender-ambiente-definicion tipo identificador valor-constante #t ambiente)
              (eopl:error 'evaluar-definicion
                          "La constante ~s es de tipo ~s y recibio ~s"
                          identificador tipo valor-constante)))))))

(define extender-ambiente-definicion
  (lambda (tipo id valor es-constante amb)
    (ambiente-extendido (vector tipo) (list id) (vector valor)
                        (vector es-constante) amb)))

(define es-lambda?
  (lambda (exp)
    (cases expresion exp
      (expresion-operaciones (primero operaciones)
        (and (null? operaciones)
             (cases operando primero
               (operando-lambda (tipos parametros cuerpo) #t)
               (else #f))))
      (else #f))))

(define cambiar-ambiente-clausura
  (lambda (proc nuevo-amb)
    (cases procedimiento proc
      (clausura (tipos parametros cuerpo amb)
        (clausura tipos parametros cuerpo nuevo-amb)))))

(define validar-tipo
  (lambda (tipo-dato valor)
    (cases tipo tipo-dato
      (tipo-simple (tp)
        (cases tipo-primitivo tp
          (entero-tipo  () (entero? valor))
          (decimal-tipo () (real? valor))
          (cadena-tipo  () (string? valor))
          (booleano-tipo () (boolean? valor))
          (void-tipo    () #t)
          (else (eopl:error 'validar-tipo "tipo primitivo ~s no soportado" tp))))
      (tipo-complejo (tc)
        (cases tipo-compuesto tc
          (lista-tipo (t)
            (and (list? valor)
                 (todos-del-tipo? t valor)))
          (vector-tipo (t)
            (and (vector-lf? valor)
                 (todos-del-tipo? t (elementos-vector->lista valor))))
          (proc-tipo  () (procedimiento? valor))
          (sat-tipo   () (instancia-sat? valor))
          (diccionario-tipo (tipo-clave tipo-valor)
            (and (diccionario? valor)
                 (todos-del-tipo? tipo-clave (obtener-claves valor))
                 (todos-del-tipo? tipo-valor (vector->list (obtener-valores valor)))))
          (else (eopl:error 'validar-tipo "tipo compuesto ~s no soportado" tc)))))))

(define todos-del-tipo?
  (lambda (tipo-prim valores)
    (cond
      ((null? valores) #t)
      ((validar-tipo (tipo-simple tipo-prim) (car valores))
       (todos-del-tipo? tipo-prim (cdr valores)))
      (else #f))))

(define evaluar-dato-primitivo
  (lambda (dato amb)
    (cases dato-primitivo dato
      (numero-lit (n) n)
      (cadena-lit (s) (quitar-comillas s))
      (true-lit  () #t)
      (false-lit () #f))))

(define evaluar-expresion
  (lambda (exp amb)
    (cases expresion exp
      (asignar-expresion (id expresion)
        (aplicar-asignacion id amb (evaluar-expresion expresion amb)))
      (expresion-operaciones (primero operaciones)
        (let* ((valor-inicial (evaluar-operando primero amb))
               (valores-adicionales
                (map (lambda (operacion)
                       (cases continuacion-operacion operacion
                         (una-operacion (op operando)
                           (evaluar-operando operando amb))))
                     operaciones))
               (operadores
                (map (lambda (operacion)
                       (cases continuacion-operacion operacion
                         (una-operacion (op operando) op)))
                     operaciones)))
          (evaluar-secuencia (cons valor-inicial valores-adicionales) operadores))))))

(define evaluar-operando
  (lambda (dato-operando amb)
    (cases operando dato-operando
      (operando-primitivo (dato)
        (evaluar-dato-primitivo dato amb))
      (operando-identificador (id resto)
        (cases resto-identificador resto
          (acceso-variable () (aplicar-ambiente amb id))
          (invocacion (argumentos) (evaluar-invocacion id argumentos amb))))
      (operando-lambda (tipos parametros cuerpo)
        (clausura tipos parametros cuerpo amb))
      (operando-parentesis (contenido)
        (cases contenido-parentesis contenido
          (contenido-vacio () '())
          (contenido-no-vacio (primera resto)
            (cases resto-parentesis resto
              (agrupacion () (evaluar-expresion primera amb))
              (elementos-lista (otras)
                (cons (evaluar-expresion primera amb)
                      (map (lambda (e) (evaluar-expresion e amb)) otras)))))))
      (operando-condicional (condicion rama-verdadera rama-falsa)
        (if (valor-verdad? (evaluar-expresion condicion amb))
            (evaluar-expresion rama-verdadera amb)
            (evaluar-expresion rama-falsa amb)))
      (operando-switch (exp-evaluada casos cuerpos cuerpo-default)
        (evaluar-switch (evaluar-expresion exp-evaluada amb)
                        casos cuerpos cuerpo-default amb))
      (ciclo-while (condicion primera restantes)
        (ejecutar-while condicion primera restantes amb))
      (ciclo-for (inicio condicion actualizacion primera restantes)
        (begin
          (evaluar-expresion inicio amb)
          (ejecutar-for condicion actualizacion primera restantes amb)))
      (imprimir-expresion (exp)
        (let ((valor (evaluar-expresion exp amb)))
          (display valor) (newline) valor))
      (bloque-expresion (primera restantes)
        (evaluar-cuerpo-secuencia primera restantes amb))
      (locales-expresion (primera-def otras-defs primera-exp otras-exps)
        (let ((ambiente-local
               (recorrer-lista-definicion (cons primera-def otras-defs) amb)))
          (evaluar-cuerpo-secuencia primera-exp otras-exps ambiente-local)))
      (primitiva-unaria-expresion (primitiva expresion)
        (evaluar-primitiva-unaria primitiva (evaluar-expresion expresion amb)))
      (lista-vacia () '())
      (vacio-predicado (lista)
        (null? (evaluar-expresion lista amb)))
      (crear-lista (elemento lista)
        (let ((cabeza (evaluar-expresion elemento amb))
              (cola   (evaluar-expresion lista    amb)))
          (cons cabeza cola)))
      (lista-predicado (lista)
        (list? (evaluar-expresion lista amb)))
      (cabeza-lista (lista)
        (let ((l (evaluar-expresion lista amb)))
          (if (null? l)
              (eopl:error 'cabeza-lista "cabeza de la lista vacia")
              (car l))))
      (cola-lista (lista)
        (let ((l (evaluar-expresion lista amb)))
          (if (null? l)
              (eopl:error 'cola-lista "cola de la lista vacia")
              (cdr l))))
      (concatenar-listas (lista1 lista2)
        (let ((l1 (evaluar-expresion lista1 amb))
              (l2 (evaluar-expresion lista2 amb)))
          (if (and (list? l1) (list? l2))
              (append l1 l2)
              (eopl:error 'concatenar-listas "Los parametros no son listas"))))
      (referencia-lista (lista posicion)
        (let ((l   (evaluar-expresion lista    amb))
              (pos (evaluar-expresion posicion amb)))
          (if (or (< pos 0) (>= pos (length l)))
              (eopl:error 'referencia-lista "posicion fuera del rango ~s" pos)
              (list-ref l pos))))
      (longitud-lista (lista)
        (let ((l (evaluar-expresion lista amb)))
          (if (list? l)
              (length l)
              (eopl:error 'longitud-lista "No es una lista ~s" l))))
      (diccionario-literal (claves valores)
        (let ((pares (map (lambda (k v)
                            (let* ((clave (evaluar-expresion k amb))
                                   (valor (evaluar-expresion v amb)))
                              (cons clave valor)))
                          claves valores)))
          (construir-diccionario (map car pares) (map cdr pares))))
      (diccionario-vacio ()
        (construir-diccionario '() '()))
      (diccionario-predicado (exp)
        (diccionario? (evaluar-expresion exp amb)))
      (referencia-diccionario (exp-dic exp-clave)
        (let* ((dic   (exigir-diccionario 'ref-dict (evaluar-expresion exp-dic  amb)))
               (clave (evaluar-expresion exp-clave amb)))
          (buscar-en-diccionario dic clave)))
      (claves-diccionario (exp)
        (obtener-claves (exigir-diccionario 'keys (evaluar-expresion exp amb))))
      (valores-diccionario (exp)
        (vector->list (obtener-valores (exigir-diccionario 'values (evaluar-expresion exp amb)))))
      (modificar-diccionario (id exp-clave exp-valor)
        (let* ((clave (evaluar-expresion exp-clave amb))
               (valor (evaluar-expresion exp-valor amb)))
          (aplicar-set-dict id amb clave valor)))
      (vector-literal (elementos)
        (construir-vector-lf (map (lambda (e) (evaluar-expresion e amb)) elementos)))
      (crear-vector (exp-tamano)
        (construir-vector-sin-inicializar (evaluar-expresion exp-tamano amb)))
      (vector-predicado (exp)
        (vector-lf? (evaluar-expresion exp amb)))
      (referencia-vector (exp-vec exp-pos)
        (let* ((vec (exigir-vector 'ref-vector (evaluar-expresion exp-vec amb)))
               (pos (evaluar-expresion exp-pos amb)))
          (buscar-en-vector vec pos)))
      (modificar-vector (id exp-pos exp-valor)
        (let* ((pos   (evaluar-expresion exp-pos   amb))
               (valor (evaluar-expresion exp-valor amb)))
          (aplicar-set-vector id amb pos valor)))
      (agregar-vector (id exp-valor)
        (aplicar-append-vector id amb (evaluar-expresion exp-valor amb)))
      (insertar-vector (id exp-pos exp-valor)
        (let* ((pos   (evaluar-expresion exp-pos   amb))
               (valor (evaluar-expresion exp-valor amb)))
          (aplicar-insert-vector id amb pos valor)))
      (eliminar-vector (exp-vec exp-pos)
        (let* ((vec (exigir-vector 'delete-val-vector (evaluar-expresion exp-vec amb)))
               (pos (evaluar-expresion exp-pos amb)))
          (quitar-de-vector! vec pos)))
      (sat-resolver (exp)
        (resolver-sat (evaluar-expresion exp amb)))
      (sat-instancia (n primera otras)
        (construir-instancia-sat n (cons primera otras)))
      (else
        (eopl:error 'evaluar-operando "operando no soportado: ~s" dato-operando)))))

(define evaluar-invocacion
  (lambda (id argumentos amb)
    (let ((proc (aplicar-ambiente amb id)))
      (if (procedimiento? proc)
          (aplicar-procedimiento
           proc
           (map (lambda (arg) (evaluar-expresion arg amb)) argumentos)
           id)
          (eopl:error 'evaluar-invocacion
                      "~a no es un procedimiento, es un ~a (~a)"
                      id (nombre-tipo-valor proc) (mostrar-valor proc))))))

(define evaluar-cuerpo-secuencia
  (lambda (primera restantes amb)
    (let loop ((valor    (evaluar-expresion primera amb))
               (pendientes restantes))
      (if (null? pendientes)
          valor
          (loop (evaluar-expresion (car pendientes) amb)
                (cdr pendientes))))))

(define evaluar-primitiva-binaria
  (lambda (prim valor1 valor2)
    (cases primitiva-binaria prim
      (suma          () (operar-numeros '+ + valor1 valor2))
      (resta         () (operar-numeros '~ - valor1 valor2))
      (multiplicacion () (operar-numeros '* * valor1 valor2))
      (division      () (dividir  valor1 valor2))
      (modulo        () (modular  valor1 valor2))
      (concat        () (concatenar valor1 valor2))
      (mayor         () (condicional? '>  valor1 valor2))
      (menor         () (condicional? '<  valor1 valor2))
      (mayor-igual   () (condicional? '>= valor1 valor2))
      (menor-igual   () (condicional? '<= valor1 valor2))
      (diferente     () (condicional? '!= valor1 valor2))
      (igual         () (condicional? '== valor1 valor2))
      (disyuncion    () (or  (valor-verdad? valor1) (valor-verdad? valor2)))
      (conjuncion    () (and (valor-verdad? valor1) (valor-verdad? valor2))))))

(define evaluar-primitiva-unaria
  (lambda (prim valor)
    (cases primitiva-unaria prim
      (longitud          () (longitud-de-cadena valor))
      (add1              () (operar-numero 'add1 (lambda (n) (+ n 1)) valor))
      (sub1              () (operar-numero 'sub1 (lambda (n) (- n 1)) valor))
      (negacion-booleana () (negar-valor valor)))))

(define operar-numeros
  (lambda (simbolo operacion valor1 valor2)
    (if (and (number? valor1) (number? valor2))
        (operacion valor1 valor2)
        (eopl:error 'evaluar-primitiva-binaria
                    "La primitiva ~s solo opera sobre int o float, se recibio: ~s y ~s"
                    simbolo valor1 valor2))))

(define operar-numero
  (lambda (simbolo operacion valor)
    (if (number? valor)
        (operacion valor)
        (eopl:error 'evaluar-primitiva-unaria
                    "La primitiva ~s solo opera sobre int o float, se recibio: ~s"
                    simbolo valor))))

(define dividir
  (lambda (valor1 valor2)
    (cond
      ((not (and (number? valor1) (number? valor2)))
       (eopl:error 'evaluar-primitiva-binaria
                   "La primitiva / solo opera sobre int o float, se recibio: ~s y ~s"
                   valor1 valor2))
      ((zero? valor2)
       (eopl:error 'evaluar-primitiva-binaria "Division por cero: ~s / ~s" valor1 valor2))
      ((and (entero? valor1) (entero? valor2)) (quotient valor1 valor2))
      (else (/ (exact->inexact valor1) (exact->inexact valor2))))))

(define modular
  (lambda (valor1 valor2)
    (cond
      ((not (and (number? valor1) (number? valor2)))
       (eopl:error 'evaluar-primitiva-binaria
                   "La primitiva mod solo opera sobre int y float, se recibio: ~s y ~s"
                   valor1 valor2))
      ((zero? valor2)
       (eopl:error 'evaluar-primitiva-binaria
                   "Modulo por cero: ~s mod ~s" valor1 valor2))
      ((and (entero? valor1) (entero? valor2)) (remainder valor1 valor2))
      (else (modulo-decimal valor1 valor2)))))

(define (modulo-decimal a b)
  (- a (* b (floor (/ a b)))))

(define entero?
  (lambda (valor)
    (and (integer? valor) (exact? valor))))

(define concatenar
  (lambda (valor1 valor2)
    (if (and (string? valor1) (string? valor2))
        (string-append valor1 valor2)
        (eopl:error 'evaluar-primitiva-binaria
                    "La primitiva concat solo opera sobre string, se recibio: ~s y ~s"
                    valor1 valor2))))

(define coercionar-tipo
  (lambda (tipo-dato valor)
    (cases tipo tipo-dato
      (tipo-simple (tp)
        (cases tipo-primitivo tp
          (decimal-tipo ()
            (if (number? valor) (exact->inexact valor) valor))
          (else valor)))
      (tipo-complejo (tc)
        (cases tipo-compuesto tc
          (vector-tipo (t) (coercionar-vector t valor))
          (else valor))))))

(define longitud-de-cadena
  (lambda (valor)
    (if (string? valor)
        (string-length valor)
        (eopl:error 'evaluar-primitiva-unaria
                    "La primitiva longitud solo opera sobre string, se recibio: ~s"
                    valor))))

(define negar-valor
  (lambda (valor)
    (cond
      ((boolean? valor) (not valor))
      ((number?  valor) (zero? valor))
      (else (eopl:error 'evaluar-primitiva-unaria
                        "La primitiva neg solo opera sobre bool o numeros, se recibio: ~s"
                        valor)))))

(define condicional?
  (lambda (operador valor1 valor2)
    (cond
      ((and (number? valor1) (number? valor2))
       (comparar-numeros operador valor1 valor2))
      ((and (boolean? valor1) (boolean? valor2))
       (comparar-numeros operador (if valor1 1 0) (if valor2 1 0)))
      ((or (and (boolean? valor1) (number? valor2))
           (and (number? valor1) (boolean? valor2)))
       (eopl:error 'evaluar-primitiva-binaria
                   "La comparacion ~a no se puede aplicar entre un ~a (~a) y un ~a (~a). Las comparaciones no se encadenan."
                   operador
                   (nombre-tipo-valor valor1) (mostrar-valor valor1)
                   (nombre-tipo-valor valor2) (mostrar-valor valor2)))
      (else
       (eopl:error 'evaluar-primitiva-binaria
                   "La comparacion ~a solo acepta int, float o bool del mismo tipo; se recibio un ~a (~a) y un ~a (~a)."
                   operador
                   (nombre-tipo-valor valor1) (mostrar-valor valor1)
                   (nombre-tipo-valor valor2) (mostrar-valor valor2))))))

(define comparar-numeros
  (lambda (operador n1 n2)
    (cond
      ((equal? '>  operador) (>  n1 n2))
      ((equal? '<  operador) (<  n1 n2))
      ((equal? '>= operador) (>= n1 n2))
      ((equal? '<= operador) (<= n1 n2))
      ((equal? '== operador) (=  n1 n2))
      ((equal? '!= operador) (not (= n1 n2)))
      (else (eopl:error 'condicional? "Operador no soportado ~s" operador)))))

(define nombre-tipo-valor
  (lambda (valor)
    (cond
      ((entero?       valor) "int")
      ((real?         valor) "float")
      ((boolean?      valor) "bool")
      ((string?       valor) "string")
      ((list?         valor) "list")
      ((vector-lf?    valor) "vector")
      ((procedimiento? valor) "proc")
      ((instancia-sat? valor) "sat")
      ((diccionario?  valor) "dict")
      (else "desconocido"))))

(define mostrar-valor
  (lambda (valor)
    (cond
      ((eq? valor #t) "True")
      ((eq? valor #f) "False")
      ((string? valor) (string-append "\"" valor "\""))
      (else valor))))

(define es-multiplicacion-division?
  (lambda (op)
    (cases primitiva-binaria op
      (multiplicacion () #t)
      (division       () #t)
      (modulo         () #t)
      (else #f))))

(define es-suma-resta?
  (lambda (op)
    (cases primitiva-binaria op
      (suma  () #t)
      (resta () #t)
      (else #f))))

(define es-concat?
  (lambda (op)
    (cases primitiva-binaria op
      (concat () #t)
      (else #f))))

(define es-comparacion?
  (lambda (op)
    (cases primitiva-binaria op
      (mayor       () #t)
      (menor       () #t)
      (mayor-igual () #t)
      (menor-igual () #t)
      (diferente   () #t)
      (igual       () #t)
      (else #f))))

(define es-conjuncion?
  (lambda (op)
    (cases primitiva-binaria op
      (conjuncion () #t)
      (else #f))))

(define es-disyuncion?
  (lambda (op)
    (cases primitiva-binaria op
      (disyuncion () #t)
      (else #f))))

(define reducir-nivel
  (lambda (valores operadores predicado)
    (letrec
        ((recorrer
          (lambda (resto-valores resto-operadores acumulado nuevos-valores nuevos-operadores)
            (if (null? resto-operadores)
                (list (append nuevos-valores (list acumulado)) nuevos-operadores)
                (let ((op       (car resto-operadores))
                      (siguiente (car resto-valores)))
                  (if (predicado op)
                      (recorrer (cdr resto-valores) (cdr resto-operadores)
                                (evaluar-primitiva-binaria op acumulado siguiente)
                                nuevos-valores nuevos-operadores)
                      (recorrer (cdr resto-valores) (cdr resto-operadores)
                                siguiente
                                (append nuevos-valores (list acumulado))
                                (append nuevos-operadores (list op)))))))))
      (recorrer (cdr valores) operadores (car valores) '() '()))))

(define evaluar-secuencia
  (lambda (valores operadores)
    (let* ((nivel-1 (reducir-nivel valores operadores es-multiplicacion-division?))
           (nivel-2 (reducir-nivel (car nivel-1) (cadr nivel-1) es-suma-resta?))
           (nivel-3 (reducir-nivel (car nivel-2) (cadr nivel-2) es-concat?))
           (nivel-4 (reducir-nivel (car nivel-3) (cadr nivel-3) es-comparacion?))
           (nivel-5 (reducir-nivel (car nivel-4) (cadr nivel-4) es-conjuncion?))
           (nivel-6 (reducir-nivel (car nivel-5) (cadr nivel-5) es-disyuncion?)))
      (if (null? (cdr (car nivel-6)))
          (car (car nivel-6))
          (eopl:error 'evaluar-secuencia "Quedaron operadores sin evaluar")))))

(define-datatype referencia referencia?
  (a-ref (posicion integer?)
         (vector  vector?)))

(define deref
  (lambda (ref)
    (cases referencia ref
      (a-ref (posicion vector) (vector-ref vector posicion)))))

(define setref!
  (lambda (ref val)
    (cases referencia ref
      (a-ref (posicion vector) (vector-set! vector posicion val)))))

(define-datatype ambiente ambiente?
  (ambiente-vacio)
  (ambiente-extendido (tipos    vector?)
                      (simbolos (list-of symbol?))
                      (valores  vector?)
                      (es-const vector?)
                      (amb      ambiente?)))

(define aplicar-ambiente-referencia
  (lambda (amb simbolo)
    (cases ambiente amb
      (ambiente-vacio ()
        (eopl:error 'aplicar-ambiente-referencia "No esta ligada para ~s" simbolo))
      (ambiente-extendido (tipos simbolos valores es-const amb)
        (let ((posicion (rib-find-position simbolo simbolos)))
          (if (number? posicion)
              (a-ref posicion valores)
              (aplicar-ambiente-referencia amb simbolo)))))))

(define aplicar-ambiente
  (lambda (amb simbolo)
    (deref (aplicar-ambiente-referencia amb simbolo))))

(define existe-ligadura?
  (lambda (amb simbolo)
    (cases ambiente amb
      (ambiente-vacio () #f)
      (ambiente-extendido (tipos simbolos valores es-const amb-anterior)
        (if (number? (rib-find-position simbolo simbolos))
            #t
            (existe-ligadura? amb-anterior simbolo))))))

(define buscar-ligadura-para-modificar
  (lambda (amb simbolo)
    (cases ambiente amb
      (ambiente-vacio ()
        (eopl:error 'buscar-ligadura-para-modificar "No esta ligada para ~s" simbolo))
      (ambiente-extendido (tipos simbolos valores es-const amb)
        (let ((posicion (rib-find-position simbolo simbolos)))
          (if (number? posicion)
              (list (a-ref posicion valores)
                    (vector-ref tipos    posicion)
                    (vector-ref es-const posicion))
              (buscar-ligadura-para-modificar amb simbolo)))))))

(define aplicar-asignacion
  (lambda (id amb valor-recibido)
    (let* ((ligadura         (buscar-ligadura-para-modificar amb id))
           (referencia       (car  ligadura))
           (tipo-variable    (cadr ligadura))
           (es-constante     (caddr ligadura))
           (valor-para-cambiar (coercionar-tipo tipo-variable valor-recibido)))
      (if es-constante
          (eopl:error 'aplicar-asignacion "No se puede cambiar la constante ~s" id)
          (if (validar-tipo tipo-variable valor-para-cambiar)
              (begin
                (setref! referencia valor-para-cambiar)
                (deref referencia))
              (eopl:error 'aplicar-asignacion
                          "La variable ~s es de tipo ~s y no se puede cambiar a ~s"
                          id tipo-variable valor-para-cambiar))))))

(define-datatype procedimiento procedimiento?
  (clausura (tipos      (list-of tipo?))
            (parametros (list-of symbol?))
            (cuerpo     expresion?)
            (amb        ambiente?)))

(define aplicar-procedimiento
  (lambda (proc argumentos nombre)
    (cases procedimiento proc
      (clausura (tipos parametros cuerpo amb)
        (if (not (= (length parametros) (length argumentos)))
            (eopl:error 'aplicar-procedimiento
                        "El procedimiento ~a espera ~a argumento(s) y recibio ~a"
                        nombre (length parametros) (length argumentos))
            (let ((valores (map coercionar-tipo tipos argumentos)))
              (begin
                (validar-argumentos tipos parametros valores nombre)
                (evaluar-expresion cuerpo
                                   (ambiente-extendido
                                    (list->vector tipos)
                                    parametros
                                    (list->vector valores)
                                    (make-vector (length parametros) #f)
                                    amb)))))))))

(define validar-argumentos
  (lambda (tipos parametros argumentos nombre)
    (cond
      ((null? tipos) #t)
      ((validar-tipo (car tipos) (car argumentos))
       (validar-argumentos (cdr tipos) (cdr parametros) (cdr argumentos) nombre))
      (else
       (eopl:error 'aplicar-procedimiento
                   "El parametro ~a del procedimiento ~a es de tipo ~s y recibio ~a"
                   (car parametros) nombre (car tipos) (mostrar-valor (car argumentos)))))))

(define-datatype diccionario diccionario?
  (un-diccionario (caja vector?)))

(define obtener-claves
  (lambda (dic)
    (cases diccionario dic
      (un-diccionario (caja) (vector-ref caja 0)))))

(define obtener-valores
  (lambda (dic)
    (cases diccionario dic
      (un-diccionario (caja) (vector-ref caja 1)))))

(define buscar-posicion-clave
  (lambda (clave claves)
    (list-index (lambda (c) (valores-iguales? c clave)) claves)))

(define buscar-en-diccionario
  (lambda (dic clave)
    (let ((pos (buscar-posicion-clave clave (obtener-claves dic))))
      (if (number? pos)
          (vector-ref (obtener-valores dic) pos)
          (eopl:error 'ref-dict "La clave ~a no existe en el diccionario"
                      (mostrar-valor clave))))))

(define poner-en-diccionario!
  (lambda (dic clave valor)
    (cases diccionario dic
      (un-diccionario (caja)
        (let ((pos (buscar-posicion-clave clave (vector-ref caja 0))))
          (if (number? pos)
              (begin (vector-set! (vector-ref caja 1) pos valor) dic)
              (begin
                (vector-set! caja 0 (append (vector-ref caja 0) (list clave)))
                (vector-set! caja 1 (list->vector
                                     (append (vector->list (vector-ref caja 1))
                                             (list valor))))
                dic)))))))

(define aplicar-set-dict
  (lambda (id amb clave valor)
    (let* ((ligadura     (buscar-ligadura-para-modificar amb id))
           (dic          (exigir-diccionario 'set-dict (deref (car ligadura))))
           (tipo-variable (cadr ligadura)))
      (begin
        (validar-par-diccionario id tipo-variable clave valor)
        (poner-en-diccionario! dic clave valor)))))

(define validar-par-diccionario
  (lambda (id tipo-variable clave valor)
    (cases tipo tipo-variable
      (tipo-complejo (tc)
        (cases tipo-compuesto tc
          (diccionario-tipo (tipo-clave tipo-valor)
            (cond
              ((not (validar-tipo (tipo-simple tipo-clave) clave))
               (eopl:error 'set-dict "Las claves de ~a son de tipo ~a, se recibio ~a"
                           id (nombre-tipo-primitivo tipo-clave) (mostrar-valor clave)))
              ((not (validar-tipo (tipo-simple tipo-valor) valor))
               (eopl:error 'set-dict "Los valores de ~a son de tipo ~a, se recibio ~a"
                           id (nombre-tipo-primitivo tipo-valor) (mostrar-valor valor)))
              (else #t)))
          (else #t)))
      (else #t))))

(define nombre-tipo-primitivo
  (lambda (tp)
    (cases tipo-primitivo tp
      (entero-tipo  () "int")
      (decimal-tipo () "float")
      (cadena-tipo  () "string")
      (booleano-tipo () "bool")
      (void-tipo    () "void"))))

(define exigir-diccionario
  (lambda (primitiva valor)
    (if (diccionario? valor)
        valor
        (eopl:error primitiva "Se esperaba un diccionario, se recibio un ~a (~a)"
                    (nombre-tipo-valor valor) (mostrar-valor valor)))))

(define construir-diccionario
  (lambda (claves valores)
    (let ((dic (un-diccionario (vector '() (vector)))))
      (letrec ((agregar
                (lambda (cs vs)
                  (cond
                    ((null? cs) dic)
                    ((number? (buscar-posicion-clave (car cs) (obtener-claves dic)))
                     (eopl:error 'diccionario "La clave ~a esta repetida"
                                 (mostrar-valor (car cs))))
                    (else
                     (begin
                       (poner-en-diccionario! dic (car cs) (car vs))
                       (agregar (cdr cs) (cdr vs))))))))
        (agregar claves valores)))))

(define-datatype vector-lf vector-lf?
  (un-vector-lf (caja vector?)))

(define obtener-elementos
  (lambda (vec)
    (cases vector-lf vec
      (un-vector-lf (caja) (vector-ref caja 0)))))

(define elementos-vector->lista
  (lambda (vec)
    (vector->list (obtener-elementos vec))))

(define tamano-vector
  (lambda (vec)
    (length (elementos-vector->lista vec))))

(define construir-vector-lf
  (lambda (elementos)
    (un-vector-lf (vector (list->vector elementos)))))

(define cambiar-elementos!
  (lambda (vec elementos)
    (cases vector-lf vec
      (un-vector-lf (caja)
        (begin
          (vector-set! caja 0 (list->vector elementos))
          vec)))))

(define exigir-vector
  (lambda (primitiva valor)
    (if (vector-lf? valor)
        valor
        (eopl:error primitiva "Se esperaba un vector, se recibio un ~a (~a)"
                    (nombre-tipo-valor valor) (mostrar-valor valor)))))

(define exigir-posicion-vector
  (lambda (primitiva pos cantidad)
    (cond
      ((not (entero? pos))
       (eopl:error primitiva "La posicion debe ser un int, se recibio un ~a (~a)"
                   (nombre-tipo-valor pos) (mostrar-valor pos)))
      ((= cantidad 0)
       (eopl:error primitiva "El vector esta vacio, la posicion ~a esta fuera de rango" pos))
      ((or (< pos 0) (>= pos cantidad))
       (eopl:error primitiva "La posicion ~a esta fuera de rango (posiciones validas: 0..~a)"
                   pos (- cantidad 1)))
      (else pos))))

(define insertar-en-lista
  (lambda (lista pos valor)
    (if (= pos 0)
        (cons valor lista)
        (cons (car lista) (insertar-en-lista (cdr lista) (- pos 1) valor)))))

(define eliminar-de-lista
  (lambda (lista pos)
    (if (= pos 0)
        (cdr lista)
        (cons (car lista) (eliminar-de-lista (cdr lista) (- pos 1))))))

(define casilla-vacia 'sin-inicializar)

(define casilla-vacia?
  (lambda (valor)
    (eqv? valor casilla-vacia)))

(define valor-por-defecto
  (lambda (tp)
    (cases tipo-primitivo tp
      (entero-tipo  () 0)
      (decimal-tipo () 0.0)
      (cadena-tipo  () "")
      (booleano-tipo () #f)
      (void-tipo    () 0))))

(define coercionar-elemento
  (lambda (tipo-prim elemento)
    (if (casilla-vacia? elemento)
        (valor-por-defecto tipo-prim)
        (coercionar-tipo (tipo-simple tipo-prim) elemento))))

(define coercionar-vector
  (lambda (tipo-prim valor)
    (if (vector-lf? valor)
        (let* ((elementos  (elementos-vector->lista valor))
               (convertidos (map (lambda (e) (coercionar-elemento tipo-prim e)) elementos)))
          (if (equal? elementos convertidos)
              valor
              (construir-vector-lf convertidos)))
        valor)))

(define construir-vector-sin-inicializar
  (lambda (tamano)
    (if (and (entero? tamano) (>= tamano 0))
        (un-vector-lf (vector (make-vector tamano casilla-vacia)))
        (eopl:error 'make-vector
                    "El tamano debe ser un int mayor o igual a 0, se recibio: ~a"
                    (mostrar-valor tamano)))))

(define buscar-en-vector
  (lambda (vec pos)
    (begin
      (exigir-posicion-vector 'ref-vector pos (tamano-vector vec))
      (let ((elemento (vector-ref (obtener-elementos vec) pos)))
        (if (casilla-vacia? elemento)
            (eopl:error 'ref-vector
                        "La posicion ~a no esta inicializada: guarda el vector en una variable vector<T>"
                        pos)
            elemento)))))

(define validar-elemento-vector
  (lambda (primitiva id tipo-variable valor)
    (cases tipo tipo-variable
      (tipo-complejo (tc)
        (cases tipo-compuesto tc
          (vector-tipo (tipo-elem)
            (let ((convertido (coercionar-tipo (tipo-simple tipo-elem) valor)))
              (if (validar-tipo (tipo-simple tipo-elem) convertido)
                  convertido
                  (eopl:error primitiva "Los elementos de ~a son de tipo ~a, se recibio ~a"
                              id (nombre-tipo-primitivo tipo-elem) (mostrar-valor valor)))))
          (else valor)))
      (else valor))))

(define aplicar-set-vector
  (lambda (id amb pos valor)
    (let* ((ligadura  (buscar-ligadura-para-modificar amb id))
           (vec       (exigir-vector 'set-vector (deref (car ligadura))))
           (elemento  (validar-elemento-vector 'set-vector id (cadr ligadura) valor)))
      (begin
        (exigir-posicion-vector 'set-vector pos (tamano-vector vec))
        (vector-set! (obtener-elementos vec) pos elemento)
        vec))))

(define aplicar-append-vector
  (lambda (id amb valor)
    (let* ((ligadura (buscar-ligadura-para-modificar amb id))
           (vec      (exigir-vector 'append-vector (deref (car ligadura))))
           (elemento (validar-elemento-vector 'append-vector id (cadr ligadura) valor)))
      (cambiar-elementos! vec (append (elementos-vector->lista vec) (list elemento))))))

(define aplicar-insert-vector
  (lambda (id amb pos valor)
    (let* ((ligadura (buscar-ligadura-para-modificar amb id))
           (vec      (exigir-vector 'insert-val-vector (deref (car ligadura))))
           (elemento (validar-elemento-vector 'insert-val-vector id (cadr ligadura) valor)))
      (begin
        (exigir-posicion-vector 'insert-val-vector pos (+ (tamano-vector vec) 1))
        (cambiar-elementos! vec (insertar-en-lista (elementos-vector->lista vec) pos elemento))))))

(define quitar-de-vector!
  (lambda (vec pos)
    (begin
      (exigir-posicion-vector 'delete-val-vector pos (tamano-vector vec))
      (cambiar-elementos! vec (eliminar-de-lista (elementos-vector->lista vec) pos)))))

(define-datatype instancia-sat instancia-sat?
  (valor-sat (num-variables integer?)
             (clausulas    (list-of (list-of integer?)))))

(define construir-instancia-sat
  (lambda (n clausulas)
    (if (and (entero? n) (> n 0))
        (let ((listas (map clausula-a-lista clausulas)))
          (begin
            (validar-literales-sat n listas)
            (valor-sat n listas)))
        (eopl:error 'instancia-sat
                    "El numero de variables debe ser un entero positivo, se recibio: ~s" n))))

(define clausula-a-lista
  (lambda (clausula)
    (cases clausula-sat clausula
      (una-clausula (primero otros)
        (map literal-a-entero (cons primero otros))))))

(define literal-a-entero
  (lambda (literal)
    (cases literal-sat literal
      (literal-positivo (n) n)
      (literal-negativo (n) n))))

(define validar-literales-sat
  (lambda (n clausulas)
    (cond
      ((null? clausulas) #t)
      (else
       (begin
         (validar-clausula-sat n (car clausulas))
         (validar-literales-sat n (cdr clausulas)))))))

(define validar-clausula-sat
  (lambda (n literales)
    (cond
      ((null? literales) #t)
      ((or (= (car literales) 0)
           (> (car literales) n)
           (< (car literales) (- 0 n)))
       (eopl:error 'instancia-sat
                   "El literal ~s esta fuera del rango 1..~s de variables"
                   (car literales) n))
      (else (validar-clausula-sat n (cdr literales))))))

(define resolver-sat
  (lambda (instancia)
    (if (instancia-sat? instancia)
        (cases instancia-sat instancia
          (valor-sat (n clausulas)
            (let ((solucion (buscar-asignacion-sat n clausulas '())))
              (if solucion
                  (list 'satisfactible   solucion)
                  (list 'insatisfactible '())))))
        (eopl:error 'solve "Se esperaba una instancia sat, se recibio ~a"
                    (nombre-tipo-valor instancia)))))

(define buscar-asignacion-sat
  (lambda (restantes clausulas asignacion)
    (if (= restantes 0)
        (if (satisface-clausulas? clausulas asignacion) asignacion #f)
        (or (buscar-asignacion-sat (- restantes 1) clausulas (append asignacion (list #f)))
            (buscar-asignacion-sat (- restantes 1) clausulas (append asignacion (list #t)))))))

(define satisface-clausulas?
  (lambda (clausulas asignacion)
    (if (null? clausulas)
        #t
        (and (satisface-clausula? (car clausulas) asignacion)
             (satisface-clausulas? (cdr clausulas) asignacion)))))

(define satisface-clausula?
  (lambda (literales asignacion)
    (if (null? literales)
        #f
        (let* ((literal (car literales))
               (valor   (list-ref asignacion (- (abs literal) 1))))
          (or (if (< literal 0) (not valor) valor)
              (satisface-clausula? (cdr literales) asignacion))))))

(define ejecutar-while
  (lambda (condicion primera restantes amb)
    (let repetir ((ultimo #f))
      (if (valor-verdad? (evaluar-expresion condicion amb))
          (repetir (evaluar-cuerpo-secuencia primera restantes amb))
          ultimo))))

(define ejecutar-for
  (lambda (condicion actualizacion primera restantes amb)
    (let repetir ((ultimo #f))
      (if (valor-verdad? (evaluar-expresion condicion amb))
          (let ((valor (evaluar-cuerpo-secuencia primera restantes amb)))
            (evaluar-expresion actualizacion amb)
            (repetir valor))
          ultimo))))

(define list-index
  (lambda (pred ls)
    (cond
      ((null? ls) #f)
      ((pred (car ls)) 0)
      (else
       (let ((resto (list-index pred (cdr ls))))
         (if (number? resto) (+ resto 1) #f))))))

(define list-find-position
  (lambda (sym los)
    (list-index (lambda (s) (eqv? s sym)) los)))

(define rib-find-position
  (lambda (sym los)
    (list-find-position sym los)))

(define quitar-comillas
  (lambda (cadena)
    (substring cadena 1 (- (string-length cadena) 1))))

(define valor-verdad?
  (lambda (valor)
    (cond
      ((boolean? valor) valor)
      ((number?  valor) (not (zero? valor)))
      (else (eopl:error 'valor-verdad?
                        "Una condicion debe ser bool o numero, se recibio: ~s"
                        valor)))))

(define valores-iguales?
  (lambda (valor1 valor2)
    (cond
      ((and (number?  valor1) (number?  valor2)) (= valor1 valor2))
      ((and (string?  valor1) (string?  valor2)) (string=? valor1 valor2))
      ((and (boolean? valor1) (boolean? valor2)) (eq? valor1 valor2))
      (else #f))))

(define evaluar-switch
  (lambda (valor casos cuerpos cuerpo-default amb)
    (cond
      ((null? casos)
       (evaluar-expresion cuerpo-default amb))
      ((valores-iguales? valor (evaluar-expresion (car casos) amb))
       (evaluar-expresion (car cuerpos) amb))
      (else
       (evaluar-switch valor (cdr casos) (cdr cuerpos) cuerpo-default amb)))))

(define logicfusion-interpretador
  (sllgen:make-rep-loop "-->" evaluar-programa
                        (sllgen:make-stream-parser
                         scanner-spec-logicfusion
                         gramatica-logicfusion)))

(logicfusion-interpretador)