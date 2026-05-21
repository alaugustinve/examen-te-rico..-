# Scripts para la entrega Copy-Fail

Archivos incluidos:

- `scripts/commit_hito.sh`: automatiza `git add` + `commit` + `tag` para cada hito.

Instrucciones rápidas:

1. Configura tu identidad Git (obligatorio):

```bash
git config user.name "TuNombre TuApellido"
git config user.email "tu@email.com"
```

2. Arrancar y preparar la VM vulnerable (desde la raíz del repo):

```bash
make setup    # compila kernel y rootfs (aprox. 20 min)
make qemu     # arranca la VM vulnerable
```

3. Dentro de la VM, genera los archivos de evidencia según `CHALLENGE.md`.

4. Sal del QEMU (Ctrl+A X) y desde el host ejecuta el script de commit:

```bash
./scripts/commit_hito.sh 1 evidence/hito1_vuln_confirmed.txt "kernel vulnerable confirmado"
# luego empuja al remoto:
git push origin HEAD --tags
```

5. Para hito 2..4 usa el mismo script cambiando el número de hito y el archivo de evidencia.

Notas:
- El script comprueba que `git config user.name` y `user.email` estén establecidos.
- No fuerza `git push`; la acción de push se hace explícitamente.
