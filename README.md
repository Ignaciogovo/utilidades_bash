# utilidades_bash
Conjuto de utilidades que voy creando






# borrado_dupli.sh

Script Bash para detectar y eliminar archivos duplicados con nombres como `(1)`, `(2)`, etc.

Comprueba que tengan el mismo tamaño y SHA256 antes de eliminarlos.

## Uso

Dar permisos:

```bash
chmod +x borrado_dupli.sh
```

Simular, sin borrar:

```bash
./borrado_dupli.sh "/ruta/a/revisar"
```

Borrar duplicados:

```bash
./borrado_dupli.sh "/ruta/a/revisar" --delete
```

Se recomienda ejecutar primero la simulación.
