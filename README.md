# Frogger Royale — base de implementação

Protótipo Android em Flutter + Flame. O kit contém código Dart, recursos originais, regras de acesso para Realtime Database e quatro testes unitários da simulação. **Não é um APK pronto nem um projeto Flutter compilado.** Não foi possível executar Dart/Flutter, Android ou Firebase no ambiente de geração; é necessário validar no computador e no projeto Firebase da equipe. As versões de dependências serão resolvidas pelo Flutter instalado.

## 1. Criar a estrutura Flutter (Windows / PowerShell)

```powershell
flutter doctor -v
flutter create --platforms=android --org com.froggerroyale frogger_royale
cd frogger_royale
flutter pub add flame flame_audio firebase_core firebase_auth firebase_database firebase_crashlytics
```

Copie `lib/main.dart`, `assets/`, `test/simulation_test.dart` e `database.rules.json` deste kit para a raiz da pasta criada, preservando os caminhos. Apague o teste padrão `test/widget_test.dart` (ele referencia o app de exemplo). Não sobrescreva todo o pubspec.yaml; acrescente apenas estas entradas sob a seção `flutter:` existente:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/audio/
```

No `android/app/src/main/AndroidManifest.xml`, confirme a permissão de internet como filha de `<manifest>`, antes de `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

## 2. Firebase

No console.firebase.google.com, crie projeto próprio (sem dados reais de terceiros). Habilite Authentication > Sign-in method > Anonymous. Crie um Realtime Database (modo bloqueado), escolha a região e publique o conteúdo de `database.rules.json` na aba Rules. As regras são para protótipo: usuários autenticados podem ler salas se souberem o código; apenas o host escreve o estado; visitantes podem ocupar slots próprios no lobby e escrever seu próprio comando na partida. Não são regras auditadas para produção e o host é confiável. Não use modo de teste público.

Instale Node.js LTS e então:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Se `flutterfire` não for encontrado, adicione `%LOCALAPPDATA%\Pub\Cache\bin` ao PATH ou use `dart pub global run flutterfire_cli:flutterfire configure`. Selecione seu projeto e Android. O comando cria `lib/firebase_options.dart`, que não faz parte do kit. Confirme que o aplicativo Android foi registrado, que o arquivo de configuração contém `databaseURL` quando necessário e que os plugins Gradle Google Services/Crashlytics foram adicionados (o CLI costuma automatizar; veja a documentação oficial se não ocorrer). Caso o endpoint da base não esteja na configuração, rode novamente `flutterfire configure` após criar a base; se necessário, ajuste `Room.roomRef` para `FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'URL_DO_SEU_REALTIME_DATABASE').ref('rooms/$c')`.

## 3. Executar e testar

```powershell
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d ID_DISPOSITIVO_1
```

Em outro terminal, execute `flutter run -d ID_DISPOSITIVO_2`. Use dois celulares/emuladores independentes e conectados à internet. Crie uma sala no primeiro, entre com o código no segundo e inicie pelo host. Teste o direcional e o swipe, expulsão, colisões, espinhos e vitória/empate. Em modo debug, o botão de Crashlytics registra uma exceção não fatal. Abra o aplicativo novamente após o teste e confirme o evento no console, não apenas a mensagem local.

## Regras implementadas na base

- 2 a 4 humanos; quatro cores; sala por código; host inicia com pelo menos 2.
- Grade 9×11: faixas de trânsito e ilhas em linhas alagadas. Água fora das ilhas é letal; sem troncos nesta primeira versão (sprite extra incluído).
- Todo sapo tem uma vida. Saltos ortogonais de uma célula, por botões ou swipe. Colisão com outro sapo fora de ilha bloqueia o salto. Ao invadir ilha segura, o ocupante é empurrado na direção do salto; se a célula seguinte estiver fora do mapa ou ocupada, o expulso é eliminado. Água, carros e espinhos eliminam.
- Zonas: 0–8 s seguras, 8–10 s aviso visual, 10–15 s espinhos, repetição. Todas sincronizadas; colisão decide no host. Trânsito acelera. Último vivo vence; morte simultânea é empate.
- O host simula em intervalos de cerca de 100 ms, publica o tempo e o estado, e os clientes enviam apenas seus últimos comandos. Veículos são derivados do tempo compartilhado, não enviados individualmente. Não há predição ou interpolação; latência pode ser perceptível; comandos muito rápidos podem ser descartados. Se o host sair pelo menu, a sala é encerrada; desconexão abrupta não tem migração/recuperação. Salas antigas não são removidas automaticamente. O host é confiável e pode adulterar a partida; não é um serviço competitivo de produção.
- A música original é reproduzida em loop; os últimos eventos compartilhados disparam sons. Eventos próximos podem ser agrupados ou perdidos por sincronização.

## Checklist para entrega

- [ ] `flutter analyze` e `flutter test` passam (corrigir incompatibilidades de versões se aparecerem).
- [ ] Duas instâncias independentes entram na mesma sala e terminam uma partida.
- [ ] Ambos mostram a mesma fase dos espinhos e o mesmo vencedor.
- [ ] Expulsão, eliminação, progressão e empate demonstrados.
- [ ] Firebase Crashlytics mostra a ocorrência, versão, tipo e stack trace quando disponíveis.
- [ ] Resumo da equipe: nomes, regras, stack, comunicação, limites e evidência da demonstração.
- [ ] Repositório GitHub com README e código; não incluir senhas, credenciais administrativas ou service account.

## Referências técnicas

- https://docs.flutter.dev/
- https://docs.flame-engine.org/
- https://firebase.google.com/docs/flutter/setup
- https://firebase.google.com/docs/database/flutter/start
- https://firebase.google.com/docs/crashlytics/get-started?platform=flutter

Todos os sprites e WAV do kit são originais, produzidos proceduralmente para o projeto. A trilha de 15 s é uma composição chiptune original; não é áudio extraído do Atari.
