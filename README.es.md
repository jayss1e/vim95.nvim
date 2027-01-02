# vim95.nvim

Neovim como el EDIT de MS-DOS en un Windows 95 japonés. [Read this in English](README.md)

![Pantalla de inicio](screenshots/start.png)

| Colores de noche | Azul original |
| --- | --- |
| ![Menú](screenshots/menu.png) | ![Edit](screenshots/edit.png) |

- Dos temas de color: `vim95`, más tranquilo para pasar horas, y `vim95-edit`, con el azul brillante de EDIT.
- Barra de menús que se abren con el ratón o con `Alt` + la letra roja.
- Teclas de función abajo, también con clic, y título centrado en cada ventana.
- Pantalla de inicio con la bandera girando. Usa imágenes reales en kitty y caracteres de colores en otras terminales.
- Sin dependencias. Los menús usan fzf-lua, telescope, snacks.picker o mini.pick si tienes alguno.

## Instalación

Hecho y probado en Neovim 0.13, en Linux. Necesita una terminal con color verdadero y una fuente con caracteres japoneses. En las capturas se usa JF Dot Shinonome Gothic.

Con `vim.pack`:

```lua
vim.pack.add({ "https://github.com/jayss1e/vim95.nvim" })
require("vim95").setup({ lang = "es" })
```

Con lazy.nvim:

```lua
{ "jayss1e/vim95.nvim", lazy = false, priority = 1000, opts = { lang = "es" } }
```

Si ya usas otro plugin para la barra de estado, las pestañas o el inicio, apágalo, o apaga esa parte aquí. Las opciones, con sus valores de fábrica, están en el [README en inglés](README.md#options).

`:Vim95 start` abre la pantalla de inicio. `:Vim95 night` y `:Vim95 edit` cambian los colores. Al poner otro tema de color, las barras se quitan. Las teclas que ya tenías asignadas antes de `setup()` no se tocan.

Para el escritorio completo está [niri-win95-jp](https://github.com/jayss1e/niri-win95-jp).

## Créditos

Están en [CREDITS.md](CREDITS.md). Código bajo la GPL-3.0. Este proyecto no tiene relación con Microsoft, NEC ni Neovim.
