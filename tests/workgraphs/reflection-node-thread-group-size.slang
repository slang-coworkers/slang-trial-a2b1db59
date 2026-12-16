// A broadcasting node runs in thread groups whose size `[numthreads]` declares,
// so the JSON reflection reports it as `threadGroupSize`, as it does for
// compute, mesh and amplification entry points. A thread-launch node may not
// declare `[numthreads]` and runs one thread per group, so it reports [1, 1, 1].

//TEST:REFLECTION(filecheck=CHECK): -target hlsl -stage node -entry main -profile lib_6_8 -experimental-feature -no-codegen
//TEST:REFLECTION(filecheck=THREAD): -target hlsl -stage node -entry threadMain -profile lib_6_8 -experimental-feature -no-codegen
import experimental.workgraph;

struct GridData
{
    uint3 grid : SV_DispatchGrid;
};

struct Record
{
    uint value;
};

[shader("node")]
[NodeLaunch("broadcasting")]
[NodeDispatchGrid(1, 1, 1)]
[numthreads(16, 4, 2)]
void main(DispatchNodeInputRecord<GridData> input)
{
}

[shader("node")]
[NodeLaunch("thread")]
void threadMain(ThreadNodeInputRecord<Record> input)
{
}

//CHECK: "name": "main",
//CHECK-NEXT: "stage": "node",
//CHECK: "threadGroupSize": [16, 4, 2]

//THREAD: "name": "threadMain",
//THREAD-NEXT: "stage": "node",
//THREAD: "threadGroupSize": [1, 1, 1]
