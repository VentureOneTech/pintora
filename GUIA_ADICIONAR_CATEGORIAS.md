# 📚 Guia: Como Adicionar Mais Categorias e Imagens

## 📋 Resumo do Sistema

O app funciona com:
- **Categorias**: Definidas no array `categories` em `ViewController.swift`
- **Imagens por categoria**: Definidas no dicionário `categoryImages` em `ViewController.swift`
- **Arquivos de imagem**: Armazenados em `Resources/Imagens/`
- **Capas das categorias**: Armazenadas em `Resources/Capas/`

---

## 🎯 Passo a Passo

### 1️⃣ Preparar os Arquivos de Imagem

Para cada nova imagem, você precisa de **2 arquivos**:
- `{nome}.jpg` - Imagem para impressão (alta qualidade)
- `{nome}_vitrine.jpg` - Thumbnail para exibição na grid

**Exemplo:**
- `acp_051.jpg` - Imagem principal
- `acp_051_vitrine.jpg` - Thumbnail

**Onde colocar:**
```
ColoringBookNew/ColoringBook/Resources/Imagens/
├── acp_051.jpg
├── acp_051_vitrine.jpg
├── acp_052.jpg
├── acp_052_vitrine.jpg
└── ...
```

### 2️⃣ Preparar a Capa da Categoria

Para cada nova categoria, você precisa de:
- `{categoria}_capa.pdf` - Capa da categoria (exibida na tela inicial)

**Exemplo:**
- `nature_capa.pdf` - Capa da categoria "nature"

**Onde colocar:**
```
ColoringBookNew/ColoringBook/Resources/Capas/
├── nature_capa.pdf
└── ...
```

### 3️⃣ Atualizar o Código

Edite o arquivo: `ColoringBook/Views/ViewController.swift`

#### 3.1 Adicionar a Nova Categoria

Encontre a linha 13:
```swift
let categories = ["florals", "geometricals", "mandalas", "zentangles", "animals"]
```

Adicione sua nova categoria:
```swift
let categories = ["florals", "geometricals", "mandalas", "zentangles", "animals", "nature"]
```

#### 3.2 Adicionar as Imagens da Nova Categoria

Encontre o dicionário `categoryImages` (linha 16):
```swift
let categoryImages: [String: [String]] = [
    "florals": ["acp_006", "acp_011", ...],
    "geometricals": ["acp_001", "acp_002", ...],
    ...
]
```

Adicione sua nova categoria com suas imagens:
```swift
let categoryImages: [String: [String]] = [
    "florals": ["acp_006", "acp_011", ...],
    "geometricals": ["acp_001", "acp_002", ...],
    "mandalas": ["acp_031", "acp_032", ...],
    "zentangles": ["acp_007", "acp_009", ...],
    "animals": ["acp_013", "acp_014", ...],
    "nature": ["acp_051", "acp_052", "acp_053", "acp_054"]  // ← Nova categoria
]
```

### 4️⃣ Adicionar Imagens a Categorias Existentes

Para adicionar mais imagens a uma categoria que já existe:

1. Adicione os arquivos de imagem em `Resources/Imagens/`
2. Adicione os nomes das imagens no array correspondente em `categoryImages`

**Exemplo - Adicionar mais imagens à categoria "florals":**
```swift
"florals": ["acp_006", "acp_011", "acp_018", "acp_019", "acp_020", "acp_022", "acp_023", "acp_024", "acp_025", "acp_026", "acp_029", "acp_051", "acp_052"]  // ← Novas imagens adicionadas
```

---

## ✅ Checklist

Antes de testar, verifique:

- [ ] Arquivos de imagem adicionados em `Resources/Imagens/` (`.jpg` e `_vitrine.jpg`)
- [ ] Capa da categoria adicionada em `Resources/Capas/` (`{categoria}_capa.pdf`)
- [ ] Categoria adicionada ao array `categories`
- [ ] Imagens adicionadas ao dicionário `categoryImages`
- [ ] Nomes das imagens sem extensão (ex: `"acp_051"` e não `"acp_051.jpg"`)
- [ ] Arquivos incluídos no projeto Xcode (verificar em `project.yml` se necessário)

---

## 📝 Exemplo Completo

Vamos adicionar uma nova categoria chamada "nature" com 4 imagens:

### 1. Arquivos necessários:
```
Resources/Imagens/
├── acp_051.jpg
├── acp_051_vitrine.jpg
├── acp_052.jpg
├── acp_052_vitrine.jpg
├── acp_053.jpg
├── acp_053_vitrine.jpg
├── acp_054.jpg
└── acp_054_vitrine.jpg

Resources/Capas/
└── nature_capa.pdf
```

### 2. Código atualizado:
```swift
// Linha 13
let categories = ["florals", "geometricals", "mandalas", "zentangles", "animals", "nature"]

// Linha 16-22
let categoryImages: [String: [String]] = [
    "florals": ["acp_006", "acp_011", "acp_018", "acp_019", "acp_020", "acp_022", "acp_023", "acp_024", "acp_025", "acp_026", "acp_029"],
    "geometricals": ["acp_001", "acp_002", "acp_003", "acp_004", "acp_005", "acp_008", "acp_028"],
    "mandalas": ["acp_031", "acp_032", "acp_033", "acp_034", "acp_035", "acp_036", "acp_037", "acp_038", "acp_039", "acp_040", "acp_041", "acp_042"],
    "zentangles": ["acp_007", "acp_009", "acp_010", "acp_012", "acp_021", "acp_027", "acp_047", "acp_048", "acp_049", "acp_050"],
    "animals": ["acp_013", "acp_014", "acp_015", "acp_016", "acp_017", "acp_030", "acp_043", "acp_044", "acp_045", "acp_046"],
    "nature": ["acp_051", "acp_052", "acp_053", "acp_054"]  // ← Nova categoria
]
```

---

## 🔍 Verificação

Após adicionar, compile o projeto:
```bash
cd ColoringBookNew
xcodebuild -project ColoringBook.xcodeproj -scheme ColoringBook -sdk iphonesimulator build
```

Se tudo estiver correto, você verá:
- ✅ Nova categoria aparecendo na tela inicial
- ✅ Capa da categoria exibida corretamente
- ✅ Imagens da categoria aparecendo na grid ao clicar na categoria

---

## 💡 Dicas

1. **Nomes das imagens**: Use um padrão consistente (ex: `acp_XXX`)
2. **Ordem das categorias**: A ordem no array `categories` define a ordem de exibição
3. **Ordem das imagens**: A ordem no array de imagens define a ordem na grid
4. **Tamanho das imagens**: 
   - Imagem principal: alta resolução (ideal para impressão)
   - Thumbnail: menor (otimizada para exibição rápida)
5. **Formato da capa**: Use PDF para melhor qualidade e escalabilidade

---

## ❓ Problemas Comuns

**Imagem não aparece:**
- Verifique se o arquivo está em `Resources/Imagens/`
- Verifique se o nome está correto (sem extensão no código)
- Verifique se ambos os arquivos existem (`.jpg` e `_vitrine.jpg`)

**Categoria não aparece:**
- Verifique se a capa está em `Resources/Capas/`
- Verifique se o nome da capa segue o padrão `{categoria}_capa.pdf`
- Verifique se a categoria está no array `categories`

**Erro ao compilar:**
- Verifique se os arquivos foram adicionados ao projeto Xcode
- Verifique a sintaxe do código Swift (vírgulas, aspas, etc.)



