# one-off: make a base of N rows in DIR (10 nodes, N/2 packages, N/2 units; unit i wants i-1 in chains of 100)
N=$1; D=$2
mkdir -p $D/data $D/queries && cp tables.toml $D/ && cp queries/wanted-by.sql $D/queries/
jq -n '[range(0;10) | {id:"n-\(.)", arch:(if .%2==0 then "arm64" else "x86_64" end)}]' | jq -c '.[]' > $D/data/nodes.json
jq -n --argjson n $N '[range(0;$n/2) | {id:"p-\(.)", repo:(["core","extra","ours"][.%3])}]' | jq -c '.[]' > $D/data/packages.json
jq -n --argjson n $N '[range(0;$n/2) | {id:"u-\(.)", kind:(["service","socket","timer","target"][.%4]), host:"n-\(.%10)", package:"p-\(.)", wants:(if .%100==0 then null else "u-\(.-1)" end)}]' | jq -c '.[]' > $D/data/units.json
