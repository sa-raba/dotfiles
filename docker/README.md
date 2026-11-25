# Docker開発環境

## イメージの作成

`PYTHON_VERSION` と `GO_VERSION` はデフォルト値を持たないため、build 時に必ず指定します。
以下のコマンドはリポジトリのルートディレクトリで実行してください。

```bash
docker build -f docker/Dockerfile --build-arg PYTHON_VERSION=3.13 --build-arg GO_VERSION=1.26 -t devbox:python3.13-go1.26 .
```

## 関連コマンド

```bash
# 初回のみ、ネットワークを作成
docker network create work-shared
# 環境の起動、接続、停止
dcu
dcb
dcs

# コンテナを削除する場合
dcd
```

`dcu` はコンテナを作成・起動し、`dcb` はコンテナの `app` サービスに接続します。
`dcs` はコンテナを保持したまま停止し、`dcd` はコンテナを削除します。
引数なしの場合は、ローカルにビルド済みのイメージから `python3.13-go1.26` などを選択します。
選択結果は同じシェルセッション中に引き継がれます。`dcu python3.13-go1.26` のように明示指定もできます。
compose ファイルは共通のものを使用し、指定した組み合わせに対応するイメージが選択されます。

ツール類は Dockerfile の build 時にインストールされます。起動時はリポジトリを
`/workspace` にマウントし、作業ツリーをそのまま利用します。compose はイメージを
build しないため、あらかじめイメージを作成しておく必要があります。別プロジェクトで
compose ファイルを使う場合は、そのプロジェクトのルートディレクトリで起動します。
