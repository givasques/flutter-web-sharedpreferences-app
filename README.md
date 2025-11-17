# Legume App – Consumo de API + Persistência com Shared Preferences

Este projeto Android foi desenvolvido com o objetivo de praticar:

- Consumo de API REST

- Persistência local com Shared Preferences

- Listagem e cadastro de itens

- Organização de telas e navegação

- Criação de widgets reutilizáveis

O aplicativo permite que o usuário informe seu RM, visualize legumes cadastrados para aquele RM, adicione novos legumes e exclua itens usando uma API própria.

## Funcionalidades Implementadas
###  1. Consumo de API

- Listagem de legumes por RM

- Cadastro de novo legume

- Exclusão de legume por ID

- Estrutura organizada em métodos (get, post, delete)

### 2. Persistência com Shared Preferences

- Armazena o RM informado pelo usuário

- Evita que o usuário precise digitar o RM toda vez que abre o app

- Salvamento simples (chave–valor)

- Leitura automática ao iniciar o app

### 3. Listagem com carregamento (loading state)

- Exibe CircularProgressIndicator enquanto a API responde

- Atualização automática da lista após cadastrar ou excluir

### 4. Formulário com validação

- Campos para imagem, título, descrição e kcal

- Visualização prévia da imagem a partir da URL

- Feedback via SnackBar

### 5. Widget Personalizado: LegumeItemLista

- Exibe os dados do legume de forma organizada

- Recebe função de callback para exclusão

- Totalmente reutilizável

## Tecnologias e Bibliotecas Utilizadas

- Dart

- Flutter

- http para requisições API

- shared_preferences para persistência de dados



## API Utilizada

Endpoints utilizados:

- GET /legumes/{rm} – lista legumes por RM

- POST /legumes – salva um novo legume

- DELETE /legumes/{rm}/{id} – remove um legume

URL BASE: https://generic-items-api-a785ff596d21.herokuapp.com
