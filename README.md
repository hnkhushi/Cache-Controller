# Hit-Under-Miss Cache Controller

A Verilog project implementing a **direct-mapped cache with one outstanding refill**. Its main feature is **hit-under-miss**: while one request is waiting for main memory, later requests that hit in other cache lines may still complete.

## Cache configuration

| Property | Value |
|---|---:|
| Address width | 16 bits |
| CPU data width | 32 bits |
| Cache lines | 4 |
| Words per line | 4 × 32 bits |
| Cache-line size | 16 bytes / 128 bits |
| Total data capacity | 64 bytes |
| Mapping | Direct-mapped |
| Outstanding refills | 1 |

```text
Address [15:0]
+----------------------+---------+---------+---------+
| Tag [15:6]           | Index   | Word    | Byte    |
| 10 bits              | [5:4]   | [3:2]   | [1:0]   |
+----------------------+---------+---------+---------+
```

## Architecture

![Cache_Architecture](images/cache_architecture.jpg)

The architecture contains three main paths:

- **Cache lookup path:** decodes the CPU address, checks the tag and reads the selected word.
- **Miss path:** saves one missed request in the MSHR and fetches its complete cache line from memory.
- **Response path:** returns either hit data or refill data with the original transaction ID.

Transaction IDs allow a later hit to respond before an earlier miss.

## Functional cases

### 1. Cache hit

If the selected line is valid and its tag matches:

- The requested 32-bit word is returned.
- No memory request is generated.
- The response contains the request's transaction ID.

### 2. Cache miss with an empty MSHR

If the tag does not match and no miss is outstanding:

- The request is accepted.
- Its tag, index, word offset and transaction ID are stored in the MSHR.
- The refill controller requests the aligned 128-bit block from memory.
- The returned block is installed in the cache.
- The originally requested word is returned to the CPU.

### 3. Hit under an outstanding miss

While memory is servicing a miss, a request that hits in a different cache line may still be accepted and completed.

Example:

| Request order | ID | Address | Result |
|---:|---:|---:|---|
| 1 | 3 | `0x0014` | Miss |
| 2 | 4 | `0x0004` | Hit under miss |
| 3 | 5 | `0x002C` | Hit under miss |

Expected response order:

```text
ID 4  ->  ID 5  ->  ID 3
 hit       hit       miss completion
```

This response order demonstrates that the cache is not globally blocked by the outstanding miss.

### 4. Second miss while a refill is active

Only one MSHR is available. A second miss is stalled until the current refill completes and the MSHR becomes free.

### 5. Access to the refill destination index

The destination cache line is reserved during refill. Requests using that same index are stalled to avoid reading or replacing the line while it is being updated.

### 6. Hit and refill response in the same cycle

Both responses share one CPU response path. The completed refill has priority, and the hit request is stalled until the response slot is available.

### 7. CPU response backpressure

If `cpu_resp_ready` is low, the cache holds `cpu_resp_valid`, response data and response ID stable until the CPU accepts them.

## Annotated waveform

![Annotated cache waveform](images/cache_waveform_annotated.png)

The waveform marks hits in green and misses in orange. The important hit-under-miss section shows requests **4** and **5** completing before the earlier miss with ID **3**.

## Current scope

- Read-only cache
- Aligned 32-bit accesses
- One outstanding refill
- No miss merging
- No write-through or write-back support
- No dirty bits
- Direct-mapped organization

