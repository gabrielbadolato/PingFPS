# PingFPS

Addon de World of Warcraft que mostra o ping junto do contador de FPS do jogo (Ctrl+R), com a mesma fonte, tamanho e cor.

```
 HOME:124
WORLD:123
FPS:236.9
```

- **WORLD**: latência do servidor de mundo — a que afeta combate, magias e movimento.
- **HOME**: latência do servidor de chat, guilda e leilão.

O contador é ligado automaticamente ao entrar no jogo ou depois de um `/reload`. Ctrl+R continua ligando e desligando os dois juntos.

## Instalação

Copie (ou clone) esta pasta para `Interface\AddOns\PingFPS` dentro da pasta do jogo e reinicie o cliente.

## Opções

Edite as variáveis no topo de `PingFPS.lua` e dê `/reload`:

| Variável | Padrão | O que faz |
| --- | --- | --- |
| `AUTO_SHOW` | `true` | Liga o FPS sozinho ao entrar / depois do `/reload` |
| `SHOW_HOME` | `true` | `false` mostra só o world, como `MS:123` |
| `ABBREVIATE` | `false` | `true` usa `H:` / `W:` em vez de `HOME:` / `WORLD:` |
| `SIZE_ADJUST` | `1.0` | Multiplicador do tamanho da fonte em relação ao FPS |
| `OFFSET_X`, `OFFSET_Y` | `0`, `1` | Ajuste fino da posição |
| `UPDATE_INTERVAL` | `0.5` | Segundos entre atualizações |
