package main

import (
	"fmt"
	"log"
	"time"
)


type logWreiter struct{}

// al impelmentar un struct que implementa la interfaz Writer, podemos personalizar el formato de salida del log
func (writer logWreiter) Write(bytes []byte) (int, error) {
	return fmt.Print(time.Now().Format("15:04:05") + " " + string(bytes))
}

func main() {
	//  desactiva los flags del logger. Por defecto Go imprime fecha y hora antes de cada mensaje — con 0 le dices que no agregue nada, así 	//  logWriter tiene control total del formato sin que el logger meta su propio timestamp encima.
	log.SetFlags(0)
	//  Write es el método que define la interfaz io.Writer en golang, y al implementarlo en nuestro struct logWriter, podemos personalizar 	// la salida del log.
	log.SetOutput(new(logWreiter))
	log.Println("Hello World")
}
