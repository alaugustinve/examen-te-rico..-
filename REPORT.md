# Reporte técnico — CVE-2026-31431 "Copy Fail"

1. Bug raíz y archivo/función:

El bug raíz se encuentra en el archivo `crypto/algif_aead.c`, específicamente en la función `_aead_recvmsg()`. El código vulnerable hace que el mismo scatterlist de destino (`dst`) y origen (`src`) apunten a la misma estructura cuando procesa operaciones AEAD con `AF_ALG` y `authencesn`. Esto se traduce en una operación in-place con páginas del page cache que en realidad provienen de un fichero mapeado o de datos de `splice()`.

2. Por qué el write a `dst[assoclen + cryptlen]` es peligroso:

Ese offset se encuentra justo después de los datos de entrada y de los datos autenticados. Si la lista de destino no está correctamente separada del origen, el kernel puede escribir bytes controlados más allá del búfer legítimo. Con `AF_ALG` y `authencesn`, el resultado es un write fuera de límites sobre páginas que en realidad pertenecen al page cache de otro fichero, como `/usr/bin/su`. Esto permite corromper código ejecutable en memoria sin tocar el disco directamente.

3. Por qué el exploit es "stealthy":

El exploit no modifica el fichero en disco, sino sólo la memoria del page cache. Usa `splice()` para colocar páginas controladas en el pipeline de `AF_ALG` y provoca la escritura fuera de límites hacia una página del cache de un binario setuid-root. Como no hay cambio de inode persistente ni se sobrescribe el archivo en el sistema de archivos, es difícil de detectar con herramientas que buscan modificaciones en disco.

4. Conexión con page cache, setuid, inodos:

El page cache es la estructura del kernel que guarda páginas de ficheros en memoria. Cuando el binario `su` se ejecuta, el kernel puede reutilizar páginas del page cache para cargar el ejecutable. Si esas páginas se corrompen antes de la ejecución, el proceso `su` se ejecuta con código modificado en memoria. Al ser `su` un binario setuid-root, el exploit alcanza privilegios de root aunque el fichero en disco no haya cambiado, porque la modificación ocurrió en el cache y no en el inode.

5. Lecciones aprendidas:

- Las APIs de criptografía del kernel son complejas y el manejo de scatter-gather debe ser seguro. Una operación in-place sólo es válida si origen y destino tienen el mismo mapeo y las mismas garantías de aliasing.
- El parche correcto es revertir la optimización in-place y operar out-of-place, manteniendo TX SGL y RX SGL separados.
- Deshabilitar `algif_aead` es una mitigación válida y sencilla, pero rompe servicios que dependen de la API crypto de usuariospace.
- La evidencia debe generarse en la VM del examen con el hostname único del estudiante y con timestamps reales.
- El trabajo de evaluación combina seguridad teórica, ingeniería de kernel y documentación de pruebas, por lo que es importante guardar evidencia, taggear commits y mantener el repo consistente.
