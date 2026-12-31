# GraphRAG Demo

本リポジトリはGraphRAGを試すサンプルコードです。
以下の書籍のサンプルコードリポジトリです。

- [徹底攻略GraphRAG〜RAGを越えたその先の検索体験を開発せよ！〜：もちっとカフェ](https://techbookfest.org/product/mS8k7jJxLPPuVn9xh3yWNn?productVariantID=2h8346wr3iJeYjqxYDZyUf)
- [徹底攻略GraphRAG〜RAGを越えたその先の検索体験を開発せよ！〜 \- もちっとカフェ \- BOOTH](https://booth.pm/ja/items/6992788)
- [GraphRAG完全ガイド　RAGを越えた検索体験の実現に向けて \| インプレス NextPublishing](https://nextpublishing.jp/book/19297.html)

本リポジトリは[LightRAG](https://github.com/HKUDS/LightRAG)をベースに実装しています。
知識グラフの階層クラスタリングには[graspologic-native](https://github.com/graspologic-org/graspologic-native)のLeiden実装を使用しています。

## 使用バージョンについて

本リポジトリは、ライブラリの切り替えに伴い、リリースタグが大きく分かれています。
お手持ちの書籍や目的に合わせて、使うタグを選んでください。

- 最新版を使いたい方は、`v3.0.0`以降をお使いください。
Microsoft GraphRAGを使わず、LightRAGのみで動作します。
- Microsoft GraphRAGを使いたい方は、`v2`系をお使いください。
`v2`系はMicrosoft GraphRAGとLightRAGの両方を含み、マルチモーダル検索にも対応しています。
- `v1`系はテキスト検索のみで、マルチモーダル検索には対応していません。

書籍との対応は次の通りです。

- 技術書典『徹底攻略GraphRAG』をお持ちの方は、`v1`系をお使いください。
- 商業誌『GraphRAG完全ガイド』をお持ちの方は、`v2`系をお使いください。

## Settings

### 環境変数の設定

はじめに`.env`ファイルを用意します。

サンプル設定として、`.env.example`を用意しています。
必要に応じてコピーしてご使用ください。

デフォルトでは、LLMはGemini API、グラフストレージはNeo4jを使用するようにしてあります。

```conf
API_KEY = "your_gemini_api_key"
API_HOST = "https://generativelanguage.googleapis.com/v1beta/openai/"
LLM_MODEL = "gemini-3.8-flash"
EMBEDDING_MODEL = "gemini-embedding-001"
EMBEDDING_DIM = 768
MAX_TOKENS = 2048
NEO4J_URI = "bolt://host.docker.internal:7687" # Auraを使用する場合はインスタンス作成時に表示されるURI名を、ファイルベースストレージを使う場合は空文字
NEO4J_USERNAME = "neo4j" # Auraを使用する場合はインスタンス作成時に表示される値
NEO4J_PASSWORD = "graphrag" # Auraを使用する場合はインスタンス作成時に表示される値
NEO4J_BROWSER_URI = "http://localhost:7474" # Auraを使用する場合はNeo4jのコンソール画面 https://console-preview.neo4j.io/tools/query
```

使用するLLMに応じて`API_HOST`、`LLM_MODEL`、`EMBEDDING_MODEL`、`EMBEDDING_DIM`は適宜変更してください。
OpenAI API互換のAPIであればいずれも指定可能です。

なお、埋め込みモデル名が`gemini-`で始まる場合はGemini APIを、それ以外は`API_HOST`のOpenAI互換エンドポイントを使います。

モデルを変えた際は、インデックスを最初から作り直してください。

### データの準備

`data`ディレクトリを作成し、使用するテキストデータを`.txt`形式で配置してください。

サンプルデータを使用する場合は以下のコマンドで取得できます。
サンプルデータは小説クリスマスキャロルのテキストデータを使用します。
```bash
make setup
```

### コンテナ起動

```bash
make up
```

で起動できます。
起動が完了したら適当なブラウザで`http://localhost:8501`を開いてください。

画面の案内にしたがって、順次処理を実行していきます。

## Neo4jの使い方について

グラフストレージとしてNeo4jを使用する場合のTipsです。

### サンプルクエリ

Neo4jでは、Cypherというグラフクエリ言語を用いてデータを操作します。
たとえば、全件取得する場合は以下を実行します。

```cypher
match (n) return n
```

### ローカルからマネージドサービスへのマイグレーション

※ neo4jのver.4.4.0以降でのみ有効

ローカル（主にDockerコンテナ）のNeo4jに保存したデータをマネージドサービスのNeo4j Auraに移行する手順です。
基本的には[公式ドキュメント](https://neo4j.com/docs/aura/classic/tutorials/migration/)にしたがいます。

コンテナ内に入って以下のコマンドを実行してください。
進捗が適宜表示されるので完了まで待つだけで完了です。

```bash
bin/neo4j-admin dump --database=neo4j --to=/dumps/neo4j
bin/neo4j-admin push-to-cloud --dump=/dumps/neo4j/file.dump --bolt-uri=neo4j+s://xxxxxxxx.databases.neo4j.io --overwrite
Selecting JVM - Version:11.0.16+8, Name:OpenJDK 64-Bit Server VM, Vendor:Oracle Corporation
Neo4j aura username (default: neo4j):neo4j
Neo4j aura password for neo4j:
Upload
....................  10%
....................  20%
....................  30%
....................  40%
....................  50%
....................  60%
....................  70%
....................  80%
....................  90%
.................... 100%
We have received your export and it is currently being loaded into your Aura instance.
You can wait here, or abort this command and head to the console to be notified of when your database is running.
Import progress (estimated)
....................  10%
....................  20%
....................  30%
....................  40%
....................  50%
....................  60%
....................  70%
....................  80%
....................  90%
.................... 100%
Your data was successfully pushed to your Aura instance.
It is safe to delete the dump file now: /dumps/neo4j
```

## Jupyterを使って可視化する場合

[yFiles](https://github.com/yWorks/yfiles-jupyter-graphs)を使って、よりリッチにグラフ構造の可視化が可能です。
使用する場合は、Jupyter Labを立ち上げる必要があります。

以下のコマンドを実行して、Jupyter Labを起動してください。

```bash
make jupyter
```
画面内に表示されたURLに任意のブラウザでアクセスしてください。
あとはお好みの`dataset`を指定して上から順に実行してください。

なお、階層クラスタリングには`graspologic-native`を使用し、グラフの表示には`yFiles Jupyter Graphs`を使用しています。
