# ARCO — Flutter + Firebase

Migração do app Android nativo (Java + servidor Node.js) para Flutter + Firebase,
mantendo as mesmas funcionalidades: gestão de "Arcos" (trabalhos acadêmicos),
etapas, upload de arquivos, chat em tempo real e fluxo docente/discente.

## O que muda em relação ao app original

| Antes | Agora |
|---|---|
| Retrofit + servidor Node.js | Cloud Firestore (leitura/escrita direta) |
| SQLite local | Firestore com streams (`snapshots()`) — sempre em tempo real |
| Socket.IO | Firestore listeners (chat e atualizações de Arco) |
| SharedPreferences (token) | Firebase Authentication (email/senha) |
| Picasso | `cached_network_image` + Firebase Storage |
| WebView + Google Docs Viewer | `flutter_pdfview` (nativo) |

## Passo a passo para rodar

### 1. Instalar dependências
```bash
flutter pub get
```

### 2. Configurar o Firebase no projeto
Você já tem um projeto Firebase criado (`arco-66bd8`, visto no `google-services.json`
enviado). Para conectar o Flutter a ele:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=arco-66bd8
```

Isso gera automaticamente o arquivo `lib/firebase_options.dart` (incluído aqui como
placeholder — **substitua pelo gerado pelo comando acima**) e registra os apps
Android e iOS no projeto Firebase.

> Importante: o `google-services.json` que você enviou está em
> `android/app/google-services.json` (já copiado). Para iOS, o `flutterfire configure`
> vai pedir para registrar um novo app iOS no console Firebase e vai gerar o
> `GoogleService-Info.plist` automaticamente.

### 3. Ativar os serviços no Console do Firebase
No [console do Firebase](https://console.firebase.google.com/project/arco-66bd8):
- **Authentication** → ativar provedor "E-mail/senha"
- **Firestore Database** → criar banco (modo produção) + aplicar as regras em `firestore.rules` (a criar — ver seção abaixo)
- **Storage** → ativar, para fotos de perfil e PDFs

### 4. Rodar o app
```bash
flutter run
```

## Estrutura de dados no Firestore

```
docentes/{uid}          → nome, formacao, email, foto
discentes/{uid}         → nome, instituicao, email, foto
arcos/{arcoId}           → nome, status, idCriador, docenteId, compartilhado, discentes[]
  └── etapas/{ordem}     → nome, resumo, status, ordem   (subcoleção, 5 docs fixos)
        └── arquivos/{id} → nome, url, criadoEm           (subcoleção)
  └── mensagens/{id}     → texto, idAutor, nomeAutor, emailAutor, data
solicitacoes/{id}        → arcoId, docenteId, nomeArco, status
```

## Regras de segurança sugeridas (Firestore) — ajustar antes de produção

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```
Essa regra é permissiva (qualquer usuário autenticado lê/escreve tudo) — serve para
desenvolvimento. Antes de publicar, refine por coleção (ex: só o `idCriador` ou
`docenteId` do Arco pode editá-lo).

## Telas migradas

| Tela Flutter | Equivalente Android |
|---|---|
| `splash_screen.dart` | SplashActivity |
| `login_screen.dart` | ActLogin |
| `pre_cadastro_screen.dart` | PreCadastroActivity |
| `cadastro_screen.dart` | ActCadastro |
| `recuperar_senha_screen.dart` | RecuperarSenhaActivity |
| `menu_principal_screen.dart` | ActMenuPrincipal |
| `novo_arco_screen.dart` | ActNovoArco |
| `arco_screen.dart` | ActArco |
| `etapa_screen.dart` | ActEtapa |
| `arquivo_screen.dart` | ActArquivo |
| `view_pdf_screen.dart` | ActViewPDF |
| `msg_screen.dart` | ActMsg |
| `solicitacoes_screen.dart` | (diálogo dentro de ActMenuPrincipal) |
| `sobre_screen.dart` | ActSobre / ActInfo |

## Imagens

Como eu recebi apenas os XMLs (que referenciam os drawables por nome, não os
arquivos em si), o código usa ícones do Material como placeholder e já está
preparado para trocar pela imagem real assim que você adicionar o arquivo —
sem precisar mexer em código. Basta salvar com o nome exato abaixo:

| Arquivo esperado | Onde é usado | O que colocar |
|---|---|---|
| `assets/images/logo.png` | Splash e tela de Login | Logo/ícone do ARCO (fundo transparente, PNG, recomendo ~512×512) |

Enquanto o arquivo não existir, o app cai automaticamente no ícone padrão
(`Icons.school`) — ou seja, você pode rodar o projeto normalmente mesmo sem
as imagens, e trocá-las depois.

### Ícone do app (launcher) e splash nativa
Essas duas não ficam dentro de `assets/` — são geradas por pacotes específicos:

```bash
flutter pub add flutter_launcher_icons flutter_native_splash --dev
```

Depois configure no `pubspec.yaml` (exemplo mínimo) apontando para o arquivo
de logo em alta resolução, e rode:
```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
Isso substitui o ícone do app na tela inicial do celular e a splash nativa
(tela branca/cor exibida antes mesmo do Flutter carregar) — diferente da
`SplashScreen` em Dart que já está no projeto, que é a tela animada de 2s
com o logo.

### Fotos de perfil (docente/discente)
Essas **não são assets locais** — continuam vindo do Firebase Storage, como
no app original (upload feito na hora do cadastro). Nenhuma ação necessária
aqui.

## Pendências / próximos passos

- Gerar `firebase_options.dart` real com `flutterfire configure`
- Registrar app iOS no Firebase e configurar `Info.plist` (permissões de câmera/fototeca)
- Definir ícone e splash screen definitivos (`flutter_launcher_icons`, `flutter_native_splash`)
- Publicar regras de segurança refinadas no Firestore e Storage
- Testar fluxo completo docente ↔ discente
- Preparar ficha na App Store Connect para publicação
