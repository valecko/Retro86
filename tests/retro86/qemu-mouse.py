# Spustí image v QEMU, mačká klávesy, pohybuje myší a ukládá snímky obrazovky.
# Použití: qemu-mouse.py IMAGE VÝSTUPNÍ_SLOŽKA "t~akce@@t~akce..." [parametry QEMU]
#   t = sekundy od spuštění; akce = shot | text:abc\n | klávesa,klávesa-klávesa | m:dx,dy,počet,ms
# Potřebuje qemu-system-x86_64, python3 a netpbm; bez KVM určuje model procesoru $CPU.
import subprocess,sys,time,os,json,socket
img,out,steps=sys.argv[1:4]
extra=sys.argv[4:]
subprocess.check_call(["qemu-img","create","-q","-f","qcow2","-b",img,"-F","raw","/tmp/d.qcow2","8G"])
kvm=["-enable-kvm","-cpu","host"] if os.path.exists("/dev/kvm") else ["-cpu",os.environ["CPU"]]
q=subprocess.Popen(["qemu-system-x86_64",*kvm,"-smp","2","-m","2048","-display","none",
 "-drive","file=/tmp/d.qcow2,if=ide","-qmp","unix:/tmp/q,server,nowait","-serial","file:"+out+"/serial.txt",*(extra or ["-vga","std"])])
t0=time.time()
while not os.path.exists("/tmp/q"): time.sleep(.1)
s=socket.socket(socket.AF_UNIX);s.connect("/tmp/q");f=s.makefile("rw")
def cmd(e,**a):
    f.write(json.dumps({"execute":e,"arguments":a})+"\n");f.flush()
    while True:
        r=json.loads(f.readline())
        if "return" in r or "error" in r: return r
f.readline();cmd("qmp_capabilities")
def key(k): cmd("send-key",keys=[{"type":"qcode","data":x} for x in k.split("-")]);time.sleep(.08)
M={" ":"spc","/":"slash",".":"dot","-":"minus","\n":"ret",">":"shift-dot","|":"shift-backslash",":":"shift-semicolon","_":"shift-minus","=":"equal",";":"semicolon","&":"shift-7",'"':"shift-apostrophe","'":"apostrophe",",":"comma","*":"shift-8"}
n=0
for st in steps.split("@@"):
    t,a=st.split("~",1);time.sleep(max(0,float(t)-(time.time()-t0)))
    if a=="shot":
        n+=1;cmd("screendump",filename=f"/tmp/{n}.ppm")
        subprocess.call(f"pnmtopng /tmp/{n}.ppm > {out}/{n}.png 2>/dev/null",shell=True);print("shot",n,time.time()-t0)
    elif a.startswith("m:"):   # m:dx,dy,počet,ms
        dx,dy,c,ms=map(int,a[2:].split(","))
        for i in range(c):
            ts=time.time()
            cmd("input-send-event",events=[{"type":"rel","data":{"axis":"x","value":dx}},{"type":"rel","data":{"axis":"y","value":dy}}])
            time.sleep(max(0,ms/1000-(time.time()-ts)))
    elif a.startswith("text:"):
        for c in a[5:].replace("\\n","\n"): key(M.get(c) or ("shift-"+c.lower() if c.isupper() else c))
    else:
        for k in a.split(","): key(k)
cmd("quit");q.wait(10)
