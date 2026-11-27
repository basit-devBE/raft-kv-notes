# Bug: an installed shard keeps no client sessions, so retried requests are applied twice.
p='internal/kv/migration.go';s=open(p).read();a='\tsm.store[s] = st\n\tsh.Status[s], sh.Unconfirmed[s] = ShardServing, true'
assert a in s;open(p,'w').write(s.replace(a,'\tst.sessions = NewSessionTable()\n'+a))
