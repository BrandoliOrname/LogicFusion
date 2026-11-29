from pathlib import Path
import json, subprocess, tempfile, sys, os
root=Path(__file__).resolve().parent
source=(root/'logic-fusion.rkt').read_text(encoding='utf-8').rsplit('(logicfusion-interpretador)',1)[0]
source=source.replace('(require racket/string)','(require racket/string (only-in racket/base with-handlers exn:fail? exn-message printf error))',1)
tests=[
('while cero','GLOBALS {} PROGRAM { proc main = lambda () { return while (False) { 1; }; }; }','#f'),
('while cinco','GLOBALS {} PROGRAM { proc main = lambda () { return LOCALS { int i = 1; list<bool> r = empty; } { while (i <= 5) { set r -> append(r, (i % 2 == 0,)); set i -> i + 1; }; r; }; }; }',"'(#f #t #f #t #f)"),
('for factorial','GLOBALS {} PROGRAM { proc main = lambda () { return LOCALS { int i = 0; int n = 1; } { for (set i -> 1; i <= 5; set i -> i + 1) { set n -> n * i; }; n; }; }; }','120'),
('for cero inicializa','GLOBALS {} PROGRAM { proc main = lambda () { return LOCALS { int i = 8; } { for (set i -> 3; False; set i -> 10) { set i -> 9; }; i; }; }; }','3'),
('for reciprocos','GLOBALS {} PROGRAM { proc main = lambda () { return LOCALS { int i = 0; list<int> xs = (1, 2, 3, 4, 5); list<float> r = empty; } { for (set i -> 0; i < length(xs); set i -> i + 1) { set r -> append(r, (1.0 / ref-list(xs, i),)); }; r; }; }; }',"'(1.0 0.5 0.3333333333333333 0.25 0.2)"),
('print retorna valor','GLOBALS {} PROGRAM { proc main = lambda () { return print(42); }; }','42'),
('while llama procedimiento','GLOBALS { proc esPar? = lambda (int x) { return x % 2 == 0; }; } PROGRAM { proc main = lambda () { return LOCALS { int i = 1; list<bool> r = empty; } { while (i <= 5) { set r -> append(r, (esPar?(i),)); set i -> i + 1; }; r; }; }; }',"'(#f #t #f #t #f)"),
('sat ejemplo proyecto','GLOBALS { sat s = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main = lambda () { return solve(s); }; }',"'(satisfactible (#f #t #t #f))"),
('sat repetidos y opuestos','GLOBALS {} PROGRAM { proc main = lambda () { return solve(FNC 1 ((1 or -1 or 1))); }; }',"'(satisfactible (#f))"),
('sat no cambia estado','GLOBALS { int x = 12; sat s = FNC 1 ((1)); } PROGRAM { proc main = lambda () { return BLOCK { solve(s); x; }; }; }','12'),
('sat retorno procedimiento','GLOBALS { proc f = lambda () { return FNC 1 ((1)); }; } PROGRAM { proc main = lambda () { return solve(f()); }; }',"'(satisfactible (#t))"),
('ciclos anidados','GLOBALS {} PROGRAM { proc main = lambda () { return LOCALS { int i = 0; int j = 0; int n = 0; } { while (i < 2) { for (set j -> 0; j < 3; set j -> j + 1) { set n -> n + 1; }; set i -> i + 1; }; n; }; }; }','6'),
('sat satisfactible','GLOBALS { sat s = FNC 2 ((1 or 2) and (-1 or -2)); } PROGRAM { proc main = lambda () { return solve(s); }; }',"'(satisfactible (#f #t))"),
('sat insatisfactible','GLOBALS { sat s = FNC 1 ((1 or 1 or 1) and (-1 or -1 or -1)); } PROGRAM { proc main = lambda () { return solve(s); }; }',"'(insatisfactible ())"),
('sat libre','GLOBALS {} PROGRAM { proc main = lambda () { return solve(FNC 3 ((1))); }; }',"'(satisfactible (#t #f #f))"),
('sat argumentos','GLOBALS { proc f = lambda (sat x) { return solve(x); }; } PROGRAM { proc main = lambda () { return f(FNC 1 ((-1))); }; }',"'(satisfactible (#f))"),
('secuencias','GLOBALS {} PROGRAM { proc main = lambda () { return LOCALS { int x = 1; } { BLOCK { set x -> x + 1; x * 3; }; }; }; }','6'),
('operaciones','GLOBALS {} PROGRAM { proc main = lambda () { return (2 + 3 * 4, 7 % 4, True and False, True or False); }; }',"'(14 3 #f #t)"),
]
errors=[('sat tipo','solve(3)','instancia sat'),('sat indice','FNC 2 ((3))','fuera del rango'),('sat cero','FNC 2 ((0))','fuera del rango'),('sat n cero','FNC 0 ((1))','positivo'),('while tipo','while ("x") { 1; }','condicion debe ser'),('for const','LOCALS { const int i = 0; } { for (set i -> 1; False; 0) { 1; }; 0; }','constante')]
source+='\n(define fallas 0)\n'
for name,program,expected in tests:
 source+=f'''(with-handlers ([exn:fail? (lambda (e) (set! fallas (+ fallas 1)) (printf "FALLO ~a: ~a\\n" {json.dumps(name)} (exn-message e)))]) (let ((v (evaluar-programa (scan&parse {json.dumps(program)})))) (if (equal? v {expected}) (printf "OK ~a\\n" {json.dumps(name)}) (begin (set! fallas (+ fallas 1)) (printf "FALLO ~a: ~s\\n" {json.dumps(name)} v)))))\n'''
for name,expr,expected in errors:
 program='GLOBALS {} PROGRAM { proc main = lambda () { return '+expr+'; }; }'
 source+=f'''(with-handlers ([exn:fail? (lambda (e) (if (string-contains? (exn-message e) {json.dumps(expected)}) (printf "OK ~a\\n" {json.dumps(name)}) (begin (set! fallas (+ fallas 1)) (printf "FALLO ~a: ~a\\n" {json.dumps(name)} (exn-message e)))))]) (let ((v (evaluar-programa (scan&parse {json.dumps(program)})))) (set! fallas (+ fallas 1)) (printf "FALLO ~a acepto ~s\\n" {json.dumps(name)} v)))\n'''
source+='(if (> fallas 0) (error "Pruebas fallidas" fallas) (printf "Todas las pruebas pasaron.\\n"))\n'
with tempfile.TemporaryDirectory(prefix='logicfusion-') as tmp:
 p=Path(tmp)/'test.rkt';p.write_text(source,encoding='utf-8')
 sys.exit(subprocess.run([os.environ.get('RACKET_EXE', r'C:\Program Files\Racket\Racket.exe'),str(p)]).returncode)
