# ベース：sparfenyuk/mcp-proxy v0.12.0（python:3.13-alpine ベース）
# このイメージには既に mcp-proxy 本体と catatonit（init system）が入ってる
FROM ghcr.io/sparfenyuk/mcp-proxy:v0.12.0

# 公式 filesystem MCP は npm パッケージなので Node.js を追加インストール
# Alpine Linux なので apt じゃなく apk を使う
# --no-cache: パッケージマネージャのキャッシュを残さない（イメージサイズ削減）
RUN apk add --no-cache nodejs npm

# Docker daemon に「このコンテナは 3010 番ポートを使うよ」と伝える
# 注意：これ自体はポートを開く宣言だけ、実際の公開は TrueNAS 側で行う
EXPOSE 3010

# 起動時のコマンド
# ベースイメージの ENTRYPOINT (`catatonit -- mcp-proxy`) に対して引数を渡す
# 最終的な実行コマンド：
#   catatonit -- mcp-proxy --host=0.0.0.0 --port=3010 -- npx -y @modelcontextprotocol/server-filesystem /vault
#
# --host=0.0.0.0  : 全ネットワークインターフェースで HTTP listen（コンテナ外から接続可能に）
# --port=3010     : 3010 番で listen
# --              : 区切り。これ以降は「mcp-proxy が起動する MCP サーバーのコマンド」
# npx -y          : Node.js のパッケージ実行ツール、-y は確認プロンプトをスキップ
# @modelcontextprotocol/server-filesystem : 公式 filesystem MCP のパッケージ名
# /vault          : MCP がアクセスを許可するディレクトリ（コンテナ内パス）
CMD ["--host=0.0.0.0", "--port=3010", "--", "npx", "-y", "@modelcontextprotocol/server-filesystem", "/vault"]
