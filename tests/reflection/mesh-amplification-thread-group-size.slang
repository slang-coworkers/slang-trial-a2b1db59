// Mesh and amplification entry points declare `[numthreads]` just like compute
// entry points, and a host needs that size to launch them (for example, Metal 4
// requires `threadsPerMeshThreadgroup` to match the shader's
// `[[required_threads_per_threadgroup]]`). The JSON reflection reports
// `threadGroupSize` for these stages, and still omits it for a stage without
// thread groups such as fragment.

//TEST:REFLECTION(filecheck=MESH): -target spirv -stage mesh -entry meshMain -no-codegen
//TEST:REFLECTION(filecheck=AMP): -target spirv -stage amplification -entry taskMain -no-codegen
//TEST:REFLECTION(filecheck=FRAG): -target spirv -stage fragment -entry fragMain -no-codegen

struct Vertex
{
    float4 position : SV_Position;
};

struct Payload
{
    uint value;
};

[shader("amplification")]
[numthreads(8, 4, 2)]
void taskMain(uint tid : SV_GroupIndex)
{
    Payload p;
    p.value = tid;
    DispatchMesh(1, 1, 1, p);
}

[shader("mesh")]
[numthreads(32, 2, 1)]
[outputtopology("triangle")]
void meshMain(out vertices Vertex verts[3], out indices uint3 tris[1])
{
    SetMeshOutputCounts(3, 1);
}

[shader("fragment")]
float4 fragMain(Vertex v) : SV_Target
{
    return v.position;
}

// MESH: "name": "meshMain",
// MESH-NEXT: "stage": "mesh",
// MESH: "threadGroupSize": [32, 2, 1]

// AMP: "name": "taskMain",
// AMP-NEXT: "stage": "amplification",
// AMP: "threadGroupSize": [8, 4, 2]

// FRAG: "name": "fragMain",
// FRAG-NEXT: "stage": "fragment",
// FRAG-NOT: "threadGroupSize"
