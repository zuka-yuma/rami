variable "ssh_allowed_cidrs" {
  type = list(string)
  description = "SSH(22/tcp)を許可する送信元 CIDR のリスト。自宅サーバーの固定 IP を想定。値は tfvars に置き、リポジトリにはコミットしない"
}
