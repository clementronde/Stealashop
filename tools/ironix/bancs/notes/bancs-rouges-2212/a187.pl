# Faux Roblox complété : task.spawn, task.wait et time(), lus par LoadingScreen (signal de fin de chargement, ShopHiddenWhileLoading, Cantin 18/12).
if (/SOURCES\["first\/LoadingScreen\.local\.luau"\]/ && s/(\n\t\ttask = \{\n)(\t\t\tdelay = function\(t, fn, \.\.\.\)\n)/\n\t\ttime = function()\n\t\t\treturn NOW\n\t\tend,$1\t\t\tspawn = function(fn, ...)\n\t\t\t\trun(coroutine.create(fn), ...)\n\t\t\tend,\n\t\t\twait = function(t)\n\t\t\t\tlocal co = coroutine.running()\n\t\t\t\tschedule(t or 0, function()\n\t\t\t\t\trun(co)\n\t\t\t\tend)\n\t\t\t\treturn coroutine.yield()\n\t\t\tend,\n$2/) {
	open(my $o, ">>", $ENV{PATCH_OK});
}
