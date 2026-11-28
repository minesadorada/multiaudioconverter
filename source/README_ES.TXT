*** Multi-Audio Converter, por minesadorada ***
Se trata de un envoltorio para la unidad audioconverter.pas, la cual, a su vez, actúa como lanzador de la excelente biblioteca de conversión multimedia FFmpeg.

** Licencia **
Esta aplicación se distribuye bajo la licencia GPL.
:Se agradece cualquier mención o crédito, aunque no es obligatorio.
:En caso de redistribución, no es necesario incluir el código fuente.
:FFmpeg se distribuye bajo la licencia LGPLv2 (consulta la sección «Ayuda/Acerca de»).

** Instalación / Despliegue **
Esta aplicación es totalmente portátil.

* Linux: *
Necesitas 2 archivos
* multiaudioconverter
* linux_lgplffmpeg.zip

* Windows: *
Necesitas 2 archivos
* multiaudioconverter.exe
* win_lgplffmpeg.zip

Colócalos juntos en la carpeta que prefieras y ejecuta `multiaudioconverter` (o `multiaudioconverter.exe`).
La ​​aplicación creará las carpetas necesarias y te ofrecerá una opción para preparar FFmpeg.

** Primera ejecución **
Es posible que aparezca un aviso indicando que no se encuentra FFmpeg; ¡no te preocupes!
:Tienes dos opciones:
* Aceptar la opción de descomprimir la copia de FFmpeg incluida (la licencia lo permite).
* Rechazarla; en el menú «Archivo» encontrarás una opción para acceder a la página de descarga de FFmpeg.

** Idiomas **
* Inglés
* Español
* Alemán

Puedes seleccionar el idioma que prefieras desde el menú.
:Si deseas que la aplicación se inicie siempre en un idioma específico, crea un acceso directo al ejecutable añadiendo el parámetro correspondiente
: `(ruta_a_la_aplicación)multiaudioconverter --lang-es`, `--lang-de` o `--lang-en`.

** Uso **
Utiliza los botones para filtrar y seleccionar los tipos de archivo de audio que deseas importar. Puedes elegir tantos como necesites.
:Usa el botón «Abrir archivos variados» (Open Mixed) para importar simultáneamente archivos de distintos formatos.
:Además de utilizar los botones para buscar o importar archivos, también puedes arrastrarlos desde tu gestor de archivos y soltarlos directamente en la ventana de la aplicación.
:La aplicación reconoce automáticamente todos los tipos de archivo que es capaz de convertir.

** Problemas **
VLC y Windows Media Player no pueden reproducir archivos .OGA (aunque es posible importarlos y convertirlos).
:Para cualquier otro problema, sugerencia, etc., por favor, publícalo en el foro de Lazarus: https//forum.lazarus.freepascal.org/
:
:Saludos,
:minesadorada