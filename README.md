# raymemory

Memoria para agentes entre conversaciones, por [MCP](https://modelcontextprotocol.io), escrita en
[raylang](https://github.com/ray-language/raylang) y guardada en
[rayvec](https://github.com/ray-language/rayvec). Un asistente (Claude Code, Claude Desktop,
raycode, cualquier cliente MCP) recuerda hechos, preferencias, decisiones y episodios de un
proyecto o de una persona, y los recupera por significado y por palabras en la siguiente
conversación.

```
$ raymemory remember "raysql escucha en el puerto 5544 por defecto" --kind fact --subject raysql --scope rayapps
Remembered m-01a27638-49f4-7c40-9818-ced0ad44a129.

$ raymemory remember "raysql escucha en el puerto 5544 por defecto" --scope rayapps
Already remembered: [m-01a27638-…] fact about raysql, today: raysql escucha en el puerto 5544 por defecto

$ raymemory recall "en qué puerto escucha raysql" --scope rayapps
[m-01a27638-…] fact about raysql, today: raysql escucha en el puerto 5544 por defecto
```

## Qué es recordar

- **Una vez.** El mismo texto dos veces (sin contar mayúsculas ni espacios) es una memoria.
- **Sin perder la historia.** Al recordar, la respuesta enseña las memorias del scope que se
  parecen de verdad (similitud coseno de rayvec de al menos `--related-min`, 0,3 por defecto,
  que va bien con el embedder `hash`; cada modelo de embeddings tiene su escala); si la nueva actualiza o contradice una, se vuelve a recordar con `replaces`: la vieja se
  queda como `superseded`, apuntando a la nueva, fuera de `recall` pero legible con `get_memory`.
- **Lo reciente pesa más.** `recall` busca (híbrida de rayvec) entre las memorias activas y sin
  caducar, y multiplica cada resultado por su recencia: vida media de 90 días, nunca menos de 1/4.
- **Lo que deja de ser verdad caduca.** `ttl_days` («Ana está de guardia esta semana»).
- **Tipos** (`fact`, `preference`, `decision`, `episode`, `note`) y **sujeto** filtran exacto.
- **Scopes.** Cada proyecto o persona es una colección de rayvec, `mem-<scope>`.

## MCP

```sh
claude mcp add raymemory -e RAYVEC_API=http://127.0.0.1:9600 -- /ruta/a/raymemory mcp --scope miproyecto
```

| Herramienta | Qué hace |
|---|---|
| `recall` (lectura) | las memorias más relacionadas con una consulta, con id, tipo, sujeto, edad, etiquetas |
| `get_memory` (lectura) | una por id, también una reemplazada |
| `remember` (escritura reversible) | guarda una; dice si ya estaba, y enseña las más cercanas |
| `forget` | borra una para siempre (para corregir, mejor `replaces`); un agente pregunta antes |

Las instrucciones del servidor le piden al modelo recordar antes de preguntar lo que ya le dijeron
y antes de decidir lo ya decidido, y guardar frases que se sostengan solas, no la conversación.

```
raymemory mcp [--scope S]
raymemory remember TEXT [--kind K] [--subject S] [--tag T]… [--replaces ID] [--ttl-days N] [--scope S]
raymemory recall QUERY [--k 5] [--kind K] [--subject S] [--scope S]
raymemory forget ID [--scope S]
--api URL (RAYVEC_API, por defecto http://127.0.0.1:9600), --token T (RAYVEC_TOKEN), RAYMEMORY_SCOPE
```

```
src/memory.ray     recordar, recuperar, reemplazar, caducar, olvidar: los metadatos sobre rayvec
src/mcpserver.ray  el servidor MCP
src/vecclient.ray  cliente del API de rayvec
src/fakevec.ray    un rayvec en memoria para los tests (los cuatro endpoints que se usan)
src/main.ray       la línea de órdenes
```

## Estado

| Qué | Estado |
|---|---|
| Recordar una vez, reemplazar sin perder, filtros, caducidad, recencia, scopes, MCP | ✅ 3 tests en VM y nativo (raylang 1.27.134; net 0.18.3, mcp 0.3.2), contra el rayvec en memoria |
| Contra rayvec de verdad | probado a mano con los binarios nativos: recordar, duplicado, recuperar, MCP; con el embedder `hash`, lo relacionado da 0,55-0,6 y lo que no, 0,08-0,18 |
| Con un modelo de embeddings y un agente de verdad | **sin probar**: en esta máquina no hay clave ni Ollama |

Necesita un rayvec que devuelva `similarity` en cada resultado (ray-language/rayvec#1); con uno
anterior no hay similitud y `remember` no enseña ninguna memoria relacionada.
