# mis-funciones-rattle

Dos módulos en [Rattle](https://github.com/anthropics/rattle), el lenguaje experimental de Anthropic inspirado en Rust, con contratos y demostraciones en AnTT. Cada función pública lleva cláusulas `requires` / `ensures`. Un build con `rattle-run --proved` solo produce un ejecutable si **todas** las obligaciones de prueba cierran.

Rattle es una vista previa de investigación, no auditada, y no debe usarse en producción. El compilador preconstruido es el de [rattleup](https://github.com/mikamika06/rattleup) `rattle-3237c1496` (commit upstream `3237c1496`), no un bootstrap desde fuente.

## Qué demuestra cada módulo

### `cuotas_uf` — cuotas y saldos en UF

Aritmética entera de punto fijo, sin coma flotante:

- montos en UF: diezmilésimas (`1 UF = 10_000`)
- valor de la UF: centésimas de peso (`1 CLP = 100`)

| Función | Qué prueba el contrato |
|---|---|
| `uf_a_centavos` | La conversión `UF × valor / 10_000` no desborda bajo los topes `MAX_UF_TT` y `MAX_VALOR_CENTAVOS`, y el resultado cabe en `MAX_CENTAVOS`. |
| `centavos_a_pesos`, `resto_centavos` | El paso a pesos enteros trunca hacia cero y `pesos × 100 + resto = centavos`, con `resto < 100`. |
| `cuota_base`, `cuota_final`, `cuota_en` | Las primeras `n-1` cuotas valen `total / n` y la última absorbe el resto. |
| `suma_calendario` | La suma de las `n` cuotas es exactamente el total. |
| `llenar_calendario` | El arreglo queda con la cuota `k` en la posición `k-1`. |
| `aplicar_pago` | Conservación exacta `pagado + aplicado + restante = total`, saldo restante no negativo, y sobrepago acotado por el pago (`aplicado + sobrepago = pago`). Si hay sobrepago, el restante es 0. |
| `saldo_restante`, `saldo_tras_cuotas` | `pagado + restante = total` y el saldo tras `k` cuotas coincide con la especificación. |

Los topes evitan el desborde de `u64`: hasta 1_000_000 UF y un valor de UF de hasta 10_000_000,00 CLP.

### `plazos_legales` — plazos y días transcurridos

Calendario gregoriano entre `1970-01-01` y `2100-12-31`. Un feriado es un `u32` `AAAAMMDD`. La lista admite hasta 8 feriados.

| Función | Qué prueba el contrato |
|---|---|
| `es_bisiesto` | Regla gregoriana: divisible por 4, salvo siglos no divisibles por 400. |
| `dias_del_mes` | Febrero tiene 28 o 29 días según el año; el resto de los meses, 30 o 31. |
| `fecha_valida` | Año, mes y día caen en el rango y el día existe en ese mes. |
| `ordinal` | Días desde `1970-01-01`, con el propio 1 de enero de 1970 en 0. |
| `dia_siguiente` | La fecha siguiente es válida y su ordinal avanza exactamente 1. |
| `sumar_dias_corridos` | Sumar `n` días corridos deja una fecha válida cuyo ordinal es el inicial más `n`. |
| `dias_transcurridos` | Si el fin no precede al inicio, el resultado es la diferencia de ordinales, no negativa. |
| `dias_transcurridos_aditivos` | Los días transcurridos son aditivos: `a→c = a→b + b→c` cuando `a ≤ b ≤ c`. |
| `es_feriado`, `es_habil` | Un día hábil es fecha válida, no sábado ni domingo, y no está en la lista de feriados. |
| `proximo_habil` | Avanza entre 1 y 16 días y aterriza en un día hábil. Con a lo sumo 8 feriados, 16 días corridos siempre contienen un día hábil. |
| `sumar_dias_habiles` | Con `n = 0` devuelve la fecha de inicio. Con `n > 0` el resultado es un día hábil y el ordinal avanza al menos `n`. |

## Instalar el toolchain

Hace falta Linux x86-64 con AVX2, `curl`, `tar` y `zstd` o `gzip`. No hace falta root ni el bootstrap de varias horas.

```sh
curl -fsSL https://raw.githubusercontent.com/mikamika06/rattleup/main/install.sh | sh
export PATH="$HOME/.rattle/bin:$PATH"
```

El instalador fija por defecto la última release; este repositorio se verificó con `rattle-3237c1496`. Para repetir esa versión:

```sh
RATTLEUP_VERSION=rattle-3237c1496 curl -fsSL https://raw.githubusercontent.com/mikamika06/rattleup/main/install.sh | sh
```

## Verificar y ejecutar las demos

```sh
./verificar.sh
```

El script instala el toolchain si falta, corre `rattle-run --proved` sobre `cuotas_uf` y `plazos_legales`, y muestra las demos. Los escenarios son genéricos: 12,5000 UF en 24 cuotas, un valor de UF de 38_000,50 CLP, y fechas de calendario sin datos personales.

Comprobación manual:

```sh
rattle-run --proved cuotas_uf
rattle-run --proved plazos_legales
```

## Estructura

```
cuotas_uf/src/main.rt
cuotas_uf/specs/Lib.antt
cuotas_uf/proofs/
plazos_legales/src/main.rt
plazos_legales/specs/Lib.antt
plazos_legales/proofs/
verificar.sh
```

`main` solo imprime la demo. Los contratos están en las funciones que `main` llama.
