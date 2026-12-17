# protoc

Compilador de Protocol Buffers. Lee los archivos `.proto` y genera el código en el lenguaje de implementación. El binario es el mismo para todos los lenguajes.

## Instalación

| Comando | Descripción |
|---|---|
| `brew install protobuf` | Instala `protoc` con Homebrew. |
| `protoc --version` | Muestra la versión instalada. Sirve para comprobar la instalación. |
| `brew upgrade protobuf` | Actualiza `protoc` a la última versión, si se instaló con Homebrew. |

# Plugins de Go para protoc

`protoc` no trae generador para Go. Estos plugins se instalan aparte, y `protoc` los busca por nombre en el `PATH`: `--go_out` usa `protoc-gen-go` y `--go-grpc_out` usa `protoc-gen-go-grpc`.

## Instalación

| Comando | Descripción |
|---|---|
| `go install google.golang.org/protobuf/cmd/protoc-gen-go@latest` | Instala el plugin que genera los structs de los `message` y su serialización (`.pb.go`). |
| `go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest` | Instala el plugin que genera, desde los `service`, la interfaz del servidor y el stub del cliente (`_grpc.pb.go`). |
| `export PATH="$PATH:$(go env GOPATH)/bin"` | Agrega al `PATH` la carpeta donde `go install` deja los binarios. Conviene ponerlo en `~/.zshrc` para que sea permanente. |
| `protoc-gen-go --version` | Comprueba la instalación del plugin de mensajes. |
| `protoc-gen-go-grpc --version` | Comprueba la instalación del plugin de gRPC. |

## Uso

| Comando | Descripción |
|---|---|
| `protoc --go_out=. --go_opt=paths=source_relative --go-grpc_out=. --go-grpc_opt=paths=source_relative archivo.proto` | Genera `archivo.pb.go` y `archivo_grpc.pb.go` junto al `.proto`. `paths=source_relative` hace que los archivos queden en la misma carpeta del `.proto`, en vez de en la ruta del `go_package`. |

# protolint

Linter y corrector para archivos `.proto` (proto2 y proto3).

## Instalación

| Comando | Descripción |
|---|---|
| `brew install protolint` | Instala protolint con Homebrew. |
| `protolint version` | Muestra la versión instalada. Sirve para comprobar la instalación. |

## Uso

| Comando | Descripción |
|---|---|
| `protolint lint .` | Revisa todos los archivos `.proto` de la carpeta actual y sus subcarpetas, y muestra los problemas encontrados. No modifica nada. |
| `protolint lint -fix .` | Corrige automáticamente los problemas que se pueden corregir solos. Los que no, los sigue mostrando. |


# Ejemplo de definicion .proto

1. Crear el archivo `.proto` y definir el `go_package`. La raíz del package debe coincidir con el nombre del módulo en `go.mod`.

   El directorio apuntado por `go_package` es donde `protoc` generará
   los archivos `.pb.go` (structs y serialización de los mensajes) y
   `_grpc.pb.go` (interfaz del servidor y stub del cliente) con la
   implementación en Go de los mensajes, tipos y funciones definidos en el `.proto`.

   ```proto
   // go.mod → module pbuff
   option go_package = "pbuff/protogen/basic";
   ```

   La ruta del `go_package` define dónde vivirá el código generado dentro del módulo. Por convención se usa un directorio `protogen/` separado de los `.proto` para no mezclar especificación con código generado. El subdirectorio final (`basic`) debe coincidir con el nombre del paquete proto.





2. Definir un `message`: representa la estructura de datos que se transmite entre cliente y servidor. Cada campo tiene un tipo, un nombre y un número de campo único (usado internamente para la serialización binaria, no es un orden ni un valor).

   ```proto
   message Hellow {
     string name = 1;
   }
   ```

3. Generar el código con `protoc` desde la raíz del proyecto:

   ```bash
   protoc --go_opt=module=pbuff --go_out=. ./proto/basic/*.proto
   ```

   | Flag | Significado |
   |---|---|
   | `--go_out=.` | Directorio base donde `protoc` escribe los archivos generados (`.` = raíz del proyecto). |
   | `--go_opt=module=pbuff` | Elimina el prefijo del módulo (`pbuff`) del `go_package` para calcular la subruta de salida. |

   Con `go_package = "pbuff/protogen/basic"` y `module=pbuff`, `protoc` construye la ruta así:
   ```
   go_out (.)  +  go_package sin prefijo (protogen/basic)  =  ./protogen/basic/basics.pb.go
   ```

   Resultado:
   ```
   grpc-protobuf/
   ├── proto/basic/basics.proto        ← especificación
   └── protogen/basic/basics.pb.go     ← código generado
   ```


# Conceptos clave

- El archivo `.pb.go` generado contiene los structs y métodos listos para usar. No hay que serializar ni deserializar manualmente — protobuf lo hace por dentro, a diferencia de HTTP donde hay que llamar `json.Unmarshal` explícitamente.

- Los archivos `.proto` son el contrato del servicio. Se comparten con cualquier cliente para que genere su propio código en su lenguaje con `protoc`.

- Para el código que lo llama, una llamada gRPC se ve como una función local, pero por debajo el mensaje viaja serializado en bytes por la red.
