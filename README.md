# BioShock Remastered – Textos en español con voces en inglés (automático)

Script para Windows que automatiza la guía de la comunidad de Steam para jugar **BioShock Remastered** con **textos en español y voces en inglés**, algo que el juego no permite elegir (solo ofrece todo en inglés o todo en español). Hace en segundos lo que la guía manual pide hacer a mano: mover, borrar y renombrar decenas de archivos.

> **Importante:** configura el juego en **español** en Steam (clic derecho en el juego → Propiedades → Idioma → Español) **antes** de aplicar el parche. Con otro idioma el parche podría no tener efecto o dejar al juego sin archivos que necesita; si pasa, usa `RESTAURAR_original.bat`.

---

## Qué incluye

| Archivo | Para qué sirve |
|---|---|
| `APLICAR_parche.bat` | Aplica el parche (doble clic). |
| `RESTAURAR_original.bat` | Deshace el parche y deja el juego como estaba. |
| `parche_bioshock_esp.ps1` | El script que hace el trabajo. Los `.bat` lo ejecutan. |

Los tres archivos deben estar **en la misma carpeta**.

---

## Instalación paso a paso

1. **Instala el juego en español** desde Steam (ver nota de arriba) y deja que termine de descargar.
2. **Cierra el juego y Steam** (evita errores de archivos en uso).
3. **Descarga** el `.zip` desde la sección [Releases](../../releases) y **extráelo** en cualquier carpeta (por ejemplo, el Escritorio). No lo ejecutes desde dentro del `.zip`.
4. **Haz doble clic en `APLICAR_parche.bat`.**
5. Espera el mensaje **"Listo: 24 archivos parcheados"**. Si ves avisos amarillos, revisa la sección de problemas.
6. **Abre el juego.** Debería tener **textos y subtítulos en español y voces en inglés**.

### Si algo sale mal o quieres volver al original

Haz doble clic en **`RESTAURAR_original.bat`**.

---

## Qué hace exactamente el script

1. **Encuentra el juego solo**, leyendo el registro de Steam y todas tus bibliotecas (funciona aunque esté en otro disco). Si falla, se puede indicar la ruta a mano (ver más abajo).
2. En `ContentBaked\pc\Sounds_Windows`:
   - Mueve al respaldo los 9 archivos de voz en español `streams_N_audio.esp_fsb` (N = 1, 2, 3, 4, 5, 6, 7, 99, aivo).
   - Renombra los `streams_N_audio.fsb` (voces en inglés) a `streams_N_audio.esp_fsb`.
3. En `ContentBaked\pc\Maps`:
   - Mueve al respaldo los 15 archivos `*_esp.bsm`.
   - Renombra los `*_int.bsm` a `*_esp.bsm`.

Así el juego, configurado en español, carga los archivos "esp" que en realidad contienen el contenido en inglés. Los textos del juego (`Localizedesp.lbf`) no se tocan y siguen en español.
4. Los archivos originales **no se borran**: quedan en `ContentBaked\pc\_backup_parche_esp`. Al estar en el mismo disco, el respaldo es instantáneo y no ocupa espacio extra.

No se tocan la música ni los demás idiomas.

---

## Uso avanzado

Desde PowerShell, en la carpeta del script:

```powershell
# Aplicar el parche indicando la ruta del juego a mano
.\parche_bioshock_esp.ps1 -GameDir "D:\Games\Steam\steamapps\common\BioShock Remastered"

# Restaurar
.\parche_bioshock_esp.ps1 -Restaurar
```

---

## Problemas frecuentes

**Dice "No encontré BioShock Remastered".**
Usa `-GameDir` con la ruta de la carpeta del juego (ver arriba).

**Avisos tipo "Falta ..._esp ... Omito".**
El juego no está instalado en español, o el parche ya estaba aplicado. Verifica el idioma en Steam y, si hace falta, usa "Verificar integridad de archivos" para restaurar los originales antes de volver a aplicar.

**Error de permisos o "acceso denegado".**
Clic derecho en `APLICAR_parche.bat` → **Ejecutar como administrador**.

**Windows SmartScreen o el antivirus advierte del `.bat`.**
Es normal con cualquier script descargado. El código es abierto y corto: puedes abrir los archivos con el Bloc de notas y leerlos antes de ejecutarlos. En SmartScreen: "Más información" → "Ejecutar de todas formas".

**Una actualización de Steam rompió algo.**
Usa "Verificar integridad de archivos" en Steam y vuelve a aplicar el parche.

---

## Método manual

Si prefieres no ejecutar scripts, puedes seguir la guía original paso a paso:
**https://steamcommunity.com/sharedfiles/filedetails/?id=764606147**

Nota: en la guía original la carpeta de sonidos aparece como `Sounds_System`, pero en las capturas (y en el juego) es `Sounds_Windows`.

---

## Agradecimientos

- A **https://steamcommunity.com/sharedfiles/filedetails/?id=764606147**, autor/a de la guía de la Comunidad de Steam en la que se basa este script.
- A **Parchis**, por la ayuda que hizo posible terminar la guía original.
- A la comunidad de Steam por mantener vivo este método.

Este proyecto solo automatiza el procedimiento descrito en esa guía; todo el mérito del descubrimiento del método es de sus autores.

---

## Aviso legal

Este proyecto **no incluye ningún archivo del juego** ni contenido con derechos de autor: solo reorganiza archivos que ya están en tu instalación legítima de BioShock Remastered. No está afiliado a 2K, Take-Two, Irrational Games ni Valve. BioShock es marca de sus respectivos propietarios.

Úsalo bajo tu propia responsabilidad. El script crea un respaldo y se puede revertir, pero se recomienda tener los archivos del juego verificados en Steam.

## Licencia

MIT. Puedes usar, modificar y compartir el script libremente, manteniendo los créditos.
