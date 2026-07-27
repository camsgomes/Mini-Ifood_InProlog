# Mini-iFood (Prolog)

Um aplicativo de delivery de comida via terminal, desenvolvido inteiramente em **Prolog**. Este projeto foi construído como requisito para a disciplina de **Paradigmas de Linguagens de Programação (PLP)**, demonstrando a transição do pensamento funcional/imperativo para a aplicação estrita dos conceitos do **Paradigma Lógico**.

## Funcionalidades

- **Navegação Dinâmica:** Filtragem de restaurantes por categoria de comida baseada em consultas lógicas.
- **Cardápio e Carrinho:** Adição de itens ao carrinho com atualização através de chamadas recursivas.
- **Sistema de Checkout Completo:**
  - Cálculo de frete baseado na extração de fatos das localidades.
  - Validação de Cupons de Desconto (verificação simultânea de existência, valor mínimo e validade).
  - Cálculo aritmético de acréscimos por forma de pagamento (Pix, Crédito, Débito).
- **Resumo do Pedido:** Exibição de nota fiscal detalhada interagindo com a saída padrão.

---

## Arquitetura do Sistema (Módulos)

O sistema foi rigorosamente modularizado para separar a declaração de conhecimento das regras de negócio e da interface, dividindo-se em 4 arquivos principais:

### 1. `Types.pl` (Base de Conhecimento)
Modela as "entidades" puramente através de **Fatos**.
- Define as verdades absolutas do sistema utilizando predicados base, como `restaurante/2`, `prato/4`, `taxa/3` e `cupom/4`.
- Declara as **Regras** mais fundamentais de relacionamento (ex: `da_categoria/2`, `cupom_valido/3`).

### 2. `FileIO.pl` (Persistência)
Atua como o elo de conexão do banco de dados, utilizando o comando `consult` para carregar as cláusulas lógicas do arquivo `Types.pl` para dentro do motor do Prolog no início da execução. 

### 3. `Logic.pl` (O Coração Lógico)
Módulo isolado de Entrada/Saída (`IO`), contendo a lógica de processamento e matemática.
- **Buscas via Motor de Inferência:** Utiliza predicados como o `findall` para pedir ao Prolog que encontre todos os elementos que unificam com determinada categoria, dispensando algoritmos manuais de filtragem.
- **Aritmética:** Avaliações de cálculos de subtotal, frete e cupons utilizando o operador lógico `is` (forçando a avaliação da expressão à direita).

### 4. `UI.pl` (Interface do Usuário)
Gerencia a interação com o teclado e a escrita no terminal.
- Como o Prolog não possui laços iterativos (`while`/`for`), o fluxo contínuo dos menus e a passagem do estado do carrinho repousam exclusivamente no uso da **Recursão**.

---

## Conceitos do Paradigma Lógico Aplicados

Este projeto demonstra, na prática, o domínio dos seguintes temas teóricos:

- **Cláusulas de Horn (Fatos e Regras):** O sistema não "manda" o computador calcular passo a passo, ele descreve o problema através de predicados verdadeiros (Fatos) e de condições de dedução lógica (Regras).
- **Unificação:** O mecanismo mais poderoso do Prolog, utilizado exaustivamente no projeto. Usado para buscar valores na base de conhecimento e para desestruturar a cabeça e a cauda das listas do carrinho (`[Indice-Quantidade | Resto]`).
- **Motor de Inferência e Estratégia de Busca:** O uso de predicados como `memberchk` e `findall` explora a capacidade do Prolog de varrer a árvore de conhecimento sozinho e entregar todas as instâncias que satisfazem a consulta.
- **Operador de Corte (Cut / `!`):** Usado estrategicamente no código (como na função `adicionar_item` e remoção de duplicatas) para podar a árvore de busca e evitar retrocessos (*Backtracking*) desnecessários quando uma solução determinística já foi encontrada, otimizando muito a execução.
- **Variáveis Anônimas (`_`):** Utilizadas de forma elegante em diversas regras e padronagens de I/O para descartar valores não utilizados no momento, reduzindo o uso de memória.

---

## Como Executar o Projeto


1. Pelo terminal, navegue até a pasta que contém o código fonte (`mini-ifood/src`).
2. Execute o programa principal através do comando:
   ```bash
   swipl main.pl
