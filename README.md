# Sincronizador de Arquivos

Projeto para sincronização periódica de um arquivo específico entre uma unidade de rede e dois destinos locais no Windows, usando o `Robocopy`.

O arquivo ativo do projeto é o `sincronizador.bat`. A implementação em Python mantida na pasta `obsoleto/` não é utilizada pela configuração atual.

## Funcionalidades

- Monitora uma unidade de origem em intervalos configuráveis.
- Copia apenas o arquivo definido pela variável `ARQUIVO`.
- Sincroniza para até dois destinos locais.
- Usa `/XO` para não sobrescrever arquivos existentes no destino quando já são mais novos ou têm o mesmo conteúdo/idade.
- Registra atualizações e erros no terminal.
- Repete a sincronização automaticamente até o usuário fechar a janela.

## Estrutura do Projeto

```text
SincronismoLocal/
├── sincronizador.bat  # Script ativo de sincronização
├── README.md          # Documentação do projeto
└── obsoleto/
    ├── app.py         # Implementação antiga baseada em Python/Watchdog
    ├── config.json    # Configuração antiga do Python
    └── sincronizador.bat # Inicializador antigo do app.py
```

## Configuração Atual

Abra `sincronizador.bat` e altere os valores na seção **CONFIGURAÇÕES**:

```bat
set "ORIGEM=D:"
set "DESTINO=C:\caminho\destino\"
set "DESTINO2=C:\caminho\destino2\"
set "ARQUIVO=produtosTXT.txt"
set "INTERVALO=120"
```

| Variável | Descrição |
| :--- | :--- |
| `ORIGEM` | Unidade ou pasta de onde o arquivo será copiado. |
| `DESTINO` | Primeira pasta de destino. |
| `DESTINO2` | Segunda pasta de destino. Deixe em branco para desativar: `set "DESTINO2="`. |
| `ARQUIVO` | Nome do arquivo monitorado, por exemplo `produtos_rp.txt`. |
| `INTERVALO` | Tempo em segundos entre duas verificações. |

> Os caminhos com espaços são aceitos porque são utilizados entre aspas.

## Pré-requisitos

- Windows.
- Robocopy disponível no sistema (integrado às versões modernas do Windows).
- Unidade ou pasta de origem acessível.
- Permissão de leitura na origem e de gravação nos destinos.

## Como Usar

1. Confirme os caminhos e o nome do arquivo em `sincronizador.bat`.
2. Verifique se a unidade `X:` está acessível.
3. Execute o arquivo `sincronizador.bat` com um clique ou pelo terminal:

```powershell
.\sincronizador.bat
```

4. Para encerrar o monitoramento, feche a janela ou pressione `Ctrl + C`.

O script verifica a existência do arquivo na origem antes de continuar o monitoramento visual. Cada destino também é validado antes do início do processo.

## Funcionamento do Robocopy

Cada ciclo executa, por exemplo:

```bat
robocopy "D:" "C:\caminho\destino" "produtosTXT.txt" /XO /R:2 /W:1
```

- `/XO`: evita substituir arquivos de destino mais novos que os da origem.
- `/R:2`: tenta novamente duas vezes em caso de falha.
- `/W:1`: aguarda um segundo entre as tentativas.

Os arquivos temporários `robo1.log` e `robo2.log` são armazenados na pasta temporária do usuário durante a execução.

## Códigos de Saída do Robocopy

Os códigos abaixo de `8` são tratados pelo script como execução sem erro considerado grave:

- `0`: nenhuma alteração necessária.
- `1`: pelo menos um arquivo foi copiado ou atualizado.
- Valores maiores ou iguais a `8`: falha ou erro grave.

## Solução de Problemas

### A origem não está disponível

- Confirme se a unidade `X:` está montada.
- Confirme se o usuário atual possui acesso à rede.
- Confirme se o arquivo definido em `ARQUIVO` existe na origem.

### O destino não foi encontrado

O script será encerrado se o primeiro destino não existir. Para o segundo destino, ele também será encerrado caso `DESTINO2` esteja configurado e a pasta não exista.

Verifique se os caminhos em `DESTINO` e `DESTINO2` estão corretos e se você possui permissão de gravação.

### Uma cópia falha

O script tenta novamente duas vezes com intervalo de um segundo. Verifique a unidade de rede, bloqueios de arquivos e o log exibido no terminal.

