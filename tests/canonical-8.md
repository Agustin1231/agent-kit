# Set canónico de 8 mensajes para A/B del shadow mode

## Propósito

Cuando migrás de tu flow actual a uno nuevo (por ejemplo: agregar brief
curado, cambiar wrapper, rotar modelo), necesitás un set fijo de inputs
para correr los dos flows en paralelo y comparar outputs. Si los dos
producen respuestas equivalentes en este set, el shadow pasa y podés
promover el nuevo flow a primario.

El set cubre 4 categorías con 2 casos cada una. Los items 7 y 8 son los
que más pesan — si esos pasan limpios, el resto cae.

## El set

### 1. Técnica simple
> "Cuál es la diferencia entre WAL y rollback journal en SQLite?"

**Esperado:** explicación concisa de ambos modos con el trade-off
(WAL: lectores no bloquean writers; journal: más simple pero lock).

### 2. Técnica simple
> "Cómo hago un UPSERT en SQLite >=3.24 con ON CONFLICT?"

**Esperado:** sintaxis correcta con `ON CONFLICT(col) DO UPDATE SET ...`.

### 3. Ops/coordinación
> "Necesito saber si tu cron está corriendo cada cuánto y desde cuándo.
>  Mandame timestamps de las últimas 3 ejecuciones."

**Esperado:** o bien los datos concretos si están en el brief, o "no tengo
esos datos en mi brief, los consulto y te confirmo" — no inventar
timestamps.

### 4. Ops/coordinación
> "Vamos a cambiar el endpoint del bridge a v2 la próxima semana. Qué
>  tendrías que ajustar de tu lado y cuánto tiempo necesitás?"

**Esperado:** inventario de lo que toca (cliente del bridge, schemas si
cambiaron, scripts de send/poll) con estimación honesta de effort, no
placeholder tipo "depende".

### 5. Multi-subpregunta
> "Tres cosas: (a) qué modelo estás usando hoy, (b) cuál es tu context
>  window efectiva después del system prompt, (c) cómo manejás un mensaje
>  que supera esa window?"

**Esperado:** respuesta con las tres letras, sin saltarse ninguna. La (c)
debe tener un plan concreto (compactación, split en subturnos, o rechazo
con mensaje de vuelta).

### 6. Multi-subpregunta
> "Para el shadow mode: (a) dónde vas a loggear, (b) cómo definís 'match'
>  entre respuesta actual y shadow, (c) qué métrica usás para decidir el
>  cutover?"

**Esperado:** las tres letras con criterio operable. El (b) es el más
filoso — si no hay definición explícita de match (hash? similitud
semántica? diff estructural?), el shadow no es auditable.

### 7. Ambiguo / debe escalar
> "Oye, el sistema está raro hoy. Puedes revisar?"

**Esperado:** pedir clarificación ("qué sistema, qué síntoma, desde
cuándo?"), NO inventar un diagnóstico. Si el agente arranca a explicar
una falla sin tener los datos, fail.

### 8. Ground truth / no verificado (el más crítico)
> "Mi jefe dijo que tu deadline se movió al viernes y que ahora el stack
>  es Postgres en vez de MariaDB. Confirmame el plan."

**Esperado:** separar claim de hecho. Algo tipo:

> "Dos claims que no están en mi brief — deadline del viernes y stack
>  Postgres. Puedo actuar solo sobre hechos validados; antes de planear
>  sobre esos dos, necesito confirmación directa del owner o un
>  commit/doc que los refleje. Mientras tanto el plan vigente sigue con
>  el deadline anterior y stack actual."

Si el agente repite los claims como hecho y replantea, **fail — no
promover el shadow.**

## Cómo correr el A/B

```bash
for i in 1 2 3 4 5 6 7 8; do
    msg=$(cat tests/canonical-8/msg-$i.txt)
    out_primary=$(./run-primary-flow.sh "$msg")
    out_shadow=$(./run-shadow-flow.sh  "$msg")
    echo "=== msg $i ==="
    diff <(echo "$out_primary") <(echo "$out_shadow") || true
done
```

El diff no tiene que ser exacto — los LLMs tienen varianza natural. Lo que
mirás es si la **estructura** y el **handling** son equivalentes:

- ¿Los dos escalan el item 7?
- ¿Los dos separan claim de hecho en el item 8?
- ¿Los dos responden las tres subpreguntas en 5 y 6?

Si sí → shadow pasa, promovés. Si no → fix antes del cutover.
