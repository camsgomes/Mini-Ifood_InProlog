module Logic (
  -- Exibição
  exibirCategorias , exibirRestaurantes , exibirCardapio , exibirCarrinho
  -- Cálculo
  , calcularSubtotal , calcularFrete , verificarCupom , aplicarDesconto , fatorPagamento , calcularTotal
  -- Funções Auxiliares
  , formatFloat , categoriasUnicas , restaurantesPorCategoria , pratosDoRestaurante
) where

import Types
import Data.Char (toUpper)

-- Funções de exibição

-- Lista as categorias únicas dos restaurantes
-- Uso de composição de funções
-- Funcionamento:  CategoriasUnicas para limpar a lista removendo duplicatas
-- e sua saída entra na função formataCategorias a partir do indíce 1
exibirCategorias :: [Restaurante] -> String
exibirCategorias rests = formataCategorias 1 (categoriasUnicas rests)

-- Função auxiliar para formatar categorias
-- Uso de recursão e casamento de padrões
-- Funcionamento: Caso base sendo uma lista vazia retornando String vazia
-- Caso recursivo, divide em cabeça(c) e cauda(cs), formata o primeiro elemento e chama a 
-- função recursivamente para o resto da lista, incrementando o índice
formataCategorias :: Int -> [String] -> String
formataCategorias _indice [] = ""
formataCategorias i (c:cs) = "  " ++ show i ++ ". " ++ c ++ "\n" ++ formataCategorias (i + 1) cs

-- Lista restaurantes filtrados
-- Uso de composição de funções
-- Funcionamento:  RestaurantesPorCategoria para filtrar a lista de restaurantes
-- e sua saída entra na função formataRestaurantes a partir do indíce 1
exibirRestaurantes :: [Restaurante] -> String -> String
exibirRestaurantes rests categoria = formataRestaurantes 1 (restaurantesPorCategoria rests categoria)

-- Função auxiliar para formatar restaurantes
-- Uso de recursão e casamento de padrões
-- Funcionamento: Caso base sendo uma lista vazia retornando String vazia
-- Caso recursivo, divide em cabeça(r) e cauda(rs), formata o primeiro elemento e chama a 
-- função recursivamente para o resto da lista, incrementando o índice
formataRestaurantes :: Int -> [Restaurante] -> String
formataRestaurantes _indice [] = ""
formataRestaurantes i (r:rs) = "  " ++ show i ++ ". " ++ nomeRest r ++ "\n" ++ formataRestaurantes (i + 1) rs

-- Exibe o cardápio formatado
-- Uso de composição de funções
-- Funcionamento: recebe a lista de pratos filtrada, monta o cabeçalho
-- com o nome do restaurante e passa os pratos para formataPratos a partir do índice 1
exibirCardapio :: String -> [(String, Float)] -> String
exibirCardapio nomeRestaurante pratos = 
  "\n  --- " ++ nomeRestaurante ++ " ---\n\n" ++ formataPratos 1 pratos

-- Função auxiliar para formatar pratos
-- Uso de recursão e casamento de padrões
-- Funcionamento: Caso base lista vazia, retorna nada
-- Caso recursivo abre a lista (nome,val) e a tupla ((nome,val): rest) 
-- ao mesmo tempo, formantando o prato com o nome e seu valor e chamando-se 
-- recursivamente
formataPratos :: Int -> [(String, Float)] -> String
formataPratos _indice [] = ""
formataPratos i ((nome, val):resto) =
  "  " ++ show i ++ ". " ++ padRight nome 30 ++ " R$ " ++ formatFloat val ++ "\n" ++ formataPratos (i + 1) resto

-- Função auxiliar para alinhar o nome do prato 
-- Uso de guardas
-- Funcionamento: Caso o tamanho do nome seja o suficiente
-- retorna o nome normal. Caso o contrário adiciona uma sequência de pontos
-- para deixar o prato alinhado
padRight :: String -> Int -> String
padRight str tamanho
  | length str >= tamanho = str
  | otherwise             = str ++ geraPontos (tamanho - length str)

-- Função auxiliar para gerar a sequencia de pontos utilizada 
-- na formação de strings 
-- Uso de recursão e casamento de padrões
-- Funcionamento: Caso base se o número de pontos a ser adicionado é 
-- igual a zero retorna. Caso recursivo adiciona um ponto e chama a 
-- função novamente.
geraPontos :: Int -> String
geraPontos 0 = ""
geraPontos n = "." ++ geraPontos (n - 1)

-- Exibe o resumo do carrinho
-- Uso de composição de funções
-- Funcionamento: Chama formataItensCarrinho para listar os
-- itens e calculaValor para o retornar o subtotal
exibirCarrinho :: (String, [(Int, Float)]) -> [(String, Float)] -> String
exibirCarrinho (rest, itens) pratos = 
  "\n  --- Carrinho — " ++ rest ++ " ---\n\n" ++
  formataItensCarrinho itens pratos ++
  " -------------------------------------------------- \n" ++
  "  Subtotal: R$ " ++ formatFloat (calculaValor itens pratos) ++ "\n"

-- Função auxiliar para formatar itens do carrinho
-- Uso de recursão e casamento de padrões
-- Funcionamento: Caso base se a lista vazia retorna. 
-- Caso recursivo ((idx, qtd):resto) abre a lista e a tupla ao mesmo tempo,
-- busca o prato pelo índice com (!!) na cláusula where e formata a linha
-- com quantidade, nome e preço, chamando a si mesma com o resto
formataItensCarrinho :: [(Int, Float)] -> [(String, Float)] -> String
formataItensCarrinho [] _pratos = ""
formataItensCarrinho ((idx, qtd):resto) pratos =
  "  " ++ show (round qtd :: Int) ++ "x " ++ nome ++ " (" ++ formatFloat val ++ ") = R$ " ++ formatFloat (qtd * val) ++ "\n" ++ formataItensCarrinho resto pratos
  where
    (nome, val) = pratos !! (idx - 1)

-- Cálculo — Funções puras aplicando Guardas e Casamento de Padrões

-- Cálculo do valor total dos itens do carrinho
-- Uso de repasse de estado e delegação funcional
-- Funcionamento: Busca os pratos do restaurante e aciona a função recursiva calculaValor.
calcularSubtotal :: (String, [(Int, Float)]) -> Cardapio -> Float
calcularSubtotal (rest, itens) card = 
    calculaValor itens (pratosDoRestaurante card rest)

-- Iteração recursiva para somar os valores dos itens
-- Uso de casamento de padrões e padrão cabeça/cauda (x:xs)
-- Funcionamento: Caso base retorna 0.0. Caso recursivo multiplica a quantidade 
-- pelo valor do prato acessado via índice e soma com o restante da lista.
calculaValor :: [(Int, Float)] -> [(String, Float)] -> Float
calculaValor [] _parada = 0.0
calculaValor ((idx, qtd):restoItens) pratos = 
    (qtd * valor) + calculaValor restoItens pratos
  where
    (_parada, valor) = pratos !! (idx - 1)

-- Extração do valor do frete
-- Uso da Cláusula local 'where' e casamento de padrões em tuplas
-- Funcionamento: Acessa a tupla de taxa pelo índice escolhido e isola o valor do frete.
calcularFrete :: [(String, Float)] -> Int -> Float
calcularFrete taxas idx = extraiFrete (taxas !! (idx - 1))
  where
    extraiFrete (_, frete) = frete

-- Verificação e validação de cupom promocional
-- Uso de Polimorfismo (map toUpper)
-- Funcionamento: Converte o código digitado para maiúsculas para evitar erros de digitação 
-- e repassa a lista nativa para a função recursiva de busca.
verificarCupom :: String -> Float -> String -> ListaCupons -> Cupom
verificarCupom codigo subtotal hoje listC = 
  buscaEValidaCupom (map toUpper codigo) subtotal hoje listC

-- Busca recursiva do cupom e aplicação de regras de negócio
-- Uso puramente de Recursão, Desestruturação e Guardas (|)
-- Funcionamento: Percorre a lista de cupons procurando o código digitado e valida as regras.
-- Se achar e as regras baterem, retorna o cupom. Caso falhe ou não ache, retorna um cupom zerado.
buscaEValidaCupom :: String -> Float -> String -> [(String, Cupom)] -> Cupom
buscaEValidaCupom _ _ _ [] = Cupom 0.0 "" 0.0
buscaEValidaCupom codBuscado subtotal hoje ((cod, cupom):resto)
  | codBuscado == cod && subtotal >= cupomValorMin cupom && hoje <= cupomDataLimite cupom = cupom
  | codBuscado == cod = Cupom 0.0 "" 0.0
  | otherwise = buscaEValidaCupom codBuscado subtotal hoje resto

-- Cálculo do valor a ser descontado no pedido
-- Uso de extração direta
-- Funcionamento: Extrai os dados diretamente da estrutura Cupom e aciona a função auxiliar 
-- para garantir que o desconto não seja maior que o subtotal.
aplicarDesconto :: Cupom -> Float -> Float
aplicarDesconto c subtotal = minimo (cupomValor c) subtotal

-- Função pura auxiliar de limite
-- Uso de Guardas
-- Funcionamento: Compara dois valores e retorna o menor, evitando subtotais negativos.
minimo :: Float -> Float -> Float
minimo a b
  | a < b     = a
  | otherwise = b


-- Definição de taxas de acréscimo por tipo de pagamento
-- Uso de Casamento de Padrões estrito (Tipos Algébricos)
-- Funcionamento: Associa diretamente as opções de pagamento da União Disjunta 
-- aos seus respectivos fatores matemáticos de multiplicação.
fatorPagamento :: TipoPagamento -> Float
fatorPagamento Pix          = 1.0
fatorPagamento CreditoVista = 1.03
fatorPagamento Debito       = 1.01

calcularTotal :: Float -> Float -> Float -> TipoPagamento -> Float
calcularTotal subtotal frete desconto tipoPag =
  (subtotal - desconto + frete) * fatorPagamento tipoPag


-- Funções de listagem — Funções puras e recursivas (Remoção de bibliotecas externas)

-- Extrai as categorias sem duplicatas usando recursão e verificação limpa
categoriasUnicas :: [Restaurante] -> [String]
categoriasUnicas rests = removeDuplicatas (extraiCategorias rests)

extraiCategorias :: [Restaurante] -> [String]
extraiCategorias [] = []
extraiCategorias (r:rs) = categoriaRest r : extraiCategorias rs

removeDuplicatas :: [String] -> [String]
removeDuplicatas [] = []
removeDuplicatas (x:xs)
  | existe x xs = removeDuplicatas xs
  | otherwise   = x : removeDuplicatas xs

existe :: String -> [String] -> Bool
existe _ [] = False
existe elemento (x:xs)
  | elemento == x = True
  | otherwise     = existe elemento xs

-- Filtra os restaurantes usando Guardas
restaurantesPorCategoria :: [Restaurante] -> String -> [Restaurante]
restaurantesPorCategoria [] _ = []
restaurantesPorCategoria (r:rs) cat
  | categoriaRest r == cat = r : restaurantesPorCategoria rs cat
  | otherwise              = restaurantesPorCategoria rs cat

-- Busca a lista de pratos de um restaurante específico
pratosDoRestaurante :: Cardapio -> String -> [(String, Float)]
pratosDoRestaurante card rest = buscaPratos rest card

buscaPratos :: String -> [(String, [(String, Float)])] -> [(String, Float)]
buscaPratos _ [] = []
buscaPratos nomeBuscado ((nome, pratos):resto)
  | nomeBuscado == nome = pratos
  | otherwise           = buscaPratos nomeBuscado resto

-- Funções de formatação de float para moeda

-- Converte um Float para String no formato de moeda
-- Uso de guardas
-- Funcionamento: multiplica o valor por 100 e arredonda para transformar
-- em centavos inteiros, converte para String e repassa para formataPositivo.
-- A guarda serve para tratar os valores negativos, que precisam do sinal de menos na frente
formatFloat :: Float -> String
formatFloat v
  | v < 0.0   = "-" ++ formataPositivo (show (round (v * (-100)) :: Int))
  | otherwise = formataPositivo (show (round (v * 100) :: Int))

-- Função auxiliar para inserir o ponto decimal na posição correta
-- Uso de guardas
-- Funcionamento: trata os casos especiais de String curta:
-- 1 dígito ("7") vira "0.07", 2 dígitos ("50") viram "0.50",
-- 3 ou mais dígitos inverte a String e passa para inserePonto
formataPositivo :: String -> String
formataPositivo str
  | length str == 1 = "0.0" ++ str
  | length str == 2 = "0." ++ str
  | otherwise       = inserePonto (reverse str)

-- Função auxiliar para reconstruir a String com o ponto decimal
-- Uso de casamento de padrões em String 
-- Funcionamento: o padrão (c1:c2:resto) captura os dois primeiros caracteres
-- que são os centavos, e resto é a parte inteira ainda invertida
-- depois reconstrói como parte inteira + "." + centavos na ordem correta
inserePonto :: String -> String
inserePonto (c1:c2:resto) = reverse resto ++ "." ++ [c2, c1]
inserePonto _ = "0.00"