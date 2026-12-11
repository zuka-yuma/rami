variable "ssh_allowed_cidrs" {
  type = list(string)
  description = "SSH(22/tcp)を許可する送信元 CIDR のリスト。自宅サーバーの固定 IP を想定。値は tfvars に置き、リポジトリにはコミットしない"
}

variable "k8s_api_allowed_cidrs" {
  type = list(string)
  description = "Kubernetes API(6443/tcp)を許可する送信元 CIDR のリスト。手元の Mac から kubectl を通すため。クラスタの管理権限そのものなので ssh_allowed_cidrs とは分けており、片方を緩めてももう片方は開かない。値は tfvars に置き、リポジトリにはコミットしない"
}
