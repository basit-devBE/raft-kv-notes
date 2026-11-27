# Bug: a shard that is still being pulled from another group accepts requests.
p='internal/kv/statemachine.go';s=open(p).read();a='\ts := ShardOf(cmd.Key)\n\tif !sm.serves(s) {'
assert s.count(a)==1;open(p,'w').write(s.replace(a,'\ts := ShardOf(cmd.Key)\n\tif !sm.serves(s) && sm.shards.Status[s] != ShardBeingPulled {'))
