# GraphRAG Demo

GraphRAGを試すサンプルコード

本リポジトリは[LightRAG](https://github.com/HKUDS/LightRAG)をベースに実装しています。知識グラフの階層クラスタリングには[graspologic-native](https://github.com/graspologic-org/graspologic-native)のLeiden実装を使用しています。

## Settings

### 環境変数の設定

`.env`ファイルを用意する。

```conf
API_KEY = "your_api_key" # OpenAI API KEY, Gemini API Key, etc.
NEO4J_URI = "bolt://host.docker.internal:7687" # Auraを使用する場合はインスタンス作成時に表示されるURI名をファイルベースストレージを使う場合は空文字
NEO4J_USERNAME = "neo4j" # Auraを使用する場合はインスタンス作成時に表示される値
NEO4J_PASSWORD = "graphrag" # Auraを使用する場合はインスタンス作成時に表示される値
NEO4J_BROWSER_URI = "http://localhost:7474" # Auraを使用する場合はNeo4jのコンソール画面 https://console-preview.neo4j.io/tools/query
```

このサンプルはOpenAI互換のLLM APIと埋め込みAPIを使う設定です。`.env`では次の値を使用します。既定はGemini APIです。

```conf
API_KEY = "your_gemini_api_key"
API_HOST = "https://generativelanguage.googleapis.com/v1beta/openai/"
LLM_MODEL = "gemini-3.8-flash"
EMBEDDING_MODEL = "gemini-embedding-001"
EMBEDDING_DIM = 768
MAX_TOKENS = 2048
```

`API_HOST`はLLM呼び出しとOpenAI互換の埋め込み呼び出しに使用します。埋め込みモデル名が`gemini-`で始まる場合はGoogle Gen AI SDKからGemini APIを直接呼び出し、文書と検索クエリにそれぞれ`RETRIEVAL_DOCUMENT`/`RETRIEVAL_QUERY`を指定します。それ以外のモデル名の場合は`API_HOST`のOpenAI互換エンドポイントを使います。`gemini-embedding-001`は複数テキストを個別にベクトル化でき、768次元への出力にも対応しています。

OpenAI APIを使う場合は、`.env`を次のように差し替えます。

```conf
API_KEY = "your_openai_api_key"
API_HOST = "https://api.openai.com/v1"
LLM_MODEL = "gpt-4o-mini"
EMBEDDING_MODEL = "text-embedding-3-small"
EMBEDDING_DIM = 1536
MAX_TOKENS = 8191
```

Claude系のAPIも、OpenAI互換のエンドポイント（プロキシ等）を用意すれば同じ方法で使えます。

`text-embedding-004`は2026年1月14日にGemini APIで停止されたため、新規利用できません。既存の`.env`に`EMBEDDING_MODEL=text-embedding-004`や`LLM_MODEL=gemini-1.5-flash`が残っている場合は、上記の値に変更してください。

埋め込みモデルを変更した場合、既存インデックスのベクトルと新しいベクトルは同じ空間ではありません。既存データをそのまま流用せず、新しい作業ディレクトリでインデックスを作り直してください。
### データの準備

`data`ディレクトリを作成し、使用するテキストデータを`.txt`形式で配置する。

サンプルデータを使用する場合は以下のコマンドで取得できる。
サンプルデータは小説クリスマスキャロルになっている。
```bash
make setup
```

### コンテナ起動

```bash
make up
```

で起動できる。
起動が完了したら適当なブラウザでhttp://localhost:8501を開く。

画面の案内にしたがって、順次処理を実行していく。

## 依存関係の管理

直接依存関係は`pyproject.toml`、解決済みの全依存関係はコミット対象の`uv.lock`で管理する。

ローカルで開発環境を構築する場合はPython 3.12とuvを用意し、以下を実行する。

```bash
uv sync --locked --no-dev
```

直接依存のバージョンを変更したときは`pyproject.toml`を編集して`uv lock`を実行する。推移的依存関係も含めて更新するときは`uv lock --upgrade`を実行し、変更内容を確認して`pyproject.toml`と`uv.lock`をコミットする。DockerビルドとCIは`uv.lock`が`pyproject.toml`と一致しない場合に失敗する。

## Neo4jの使い方について

グラフストレージとしてNeo4jを使用する場合のTipsを記載する。

### サンプルクエリ

Neo4jでは、Cypherというグラフクエリ言語を用いてデータを操作する。
たとえば、全件取得する場合は以下を実行する。

```cypher
match (n) return n
```

### ローカルからマネージドサービスへのマイグレーション

※neo4jのver.4.4.0以降でのみ有効

ローカル（主にDockerコンテナ）のNeo4jに保存したデータをマネージドサービスのNeo4j Auraに移行する手順を示す。
基本的には[公式ドキュメント](https://neo4j.com/docs/aura/classic/tutorials/migration/)にしたがう。

コンテナ内に入って以下のコマンドを実行する。
進捗が適宜表示されるので完了まで待つ。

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

[yFiles](https://github.com/yWorks/yfiles-jupyter-graphs)を使って可視化したい場合は、Jupyter Labを立ち上げる必要がある。
階層クラスタリングには`graspologic-native`を使用し、グラフの表示には`yFiles Jupyter Graphs`を使用している。

以下のコマンドを実行して、Jupyter Labを起動する。

```bash
docker-compose exec app jupyter lab --allow-root --ip 0.0.0.0
```

あとはお好みの`dataset`を指定して上から順に実行する。
