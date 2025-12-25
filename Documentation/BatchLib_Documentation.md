# BatchLib Documentation

## Overview
BatchLib provides batch processing capabilities for grouping and processing multiple operations efficiently. It's designed to handle operations that need to be batched together for performance optimization.

## Core Components

### Batcher Class
The main class that manages batch processing operations.

**Location**: [`TLib/BatchLib/Batcher.luau`](TLib/BatchLib/Batcher.luau)

**Key Features**:
- Groups multiple operations into batches for efficient processing
- Supports both FIFO (Add) and LIFO (AddFirst) insertion
- Uses discriminator keys to separate different batch types
- Processes batches asynchronously using task.defer
- Thread-safe batch processing with automatic cleanup

**API Reference**:

#### Constructor
```lua
local Batcher = require(TLib.BatchLib.Batcher)
local batcher = Batcher.new()
```

#### Methods

**AddFirst(element, discriminator)**
- Adds an element to the front of the batch (LIFO)
- Parameters:
  - `element`: The element to add to the batch
  - `discriminator`: Optional key to group batches (defaults to "Default")
- Usage: `batcher:AddFirst(item, "priorityActions")`

**Add(element, discriminator)**
- Adds an element to the end of the batch (FIFO)
- Parameters:
  - `element`: The element to add to the batch
  - `discriminator`: Optional key to group batches (defaults to "Default")
- Usage: `batcher:Add(item, "playerActions")`

#### Events

**OnProcess**
- Fires when a batch is ready to be processed
- Callback signature: `(batch: {ElementType}, discriminator: string | "Default") -> ()`
- Usage: `batcher.OnProcess:Connect(function(batch, discriminator) ... end)`

## Type Definitions

**Location**: [`TLib/BatchLib/BatchLibTypes.luau`](TLib/BatchLib/BatchLibTypes.luau)

### Batch<ElementType>
```lua
export type Batch<ElementType = any> = {ElementType}
```
Represents a collection of elements of the same type.

### Batcher<ElementType>
```lua
export type Batcher<ElementType = any> = setmetatable<{}, BatcherMT<ElementType>> & {
    _processorThreads : {thread},
    _batches : {Batch<ElementType>},
    OnProcess : OrderedSignalTypes.OrderedSignal<(batch : Batch<ElementType>, discriminator : any | "Default") -> ()>
}
```

## Usage Examples

### Basic Batch Processing
```lua
local Batcher = require(TLib.BatchLib.Batcher)
local batcher = Batcher.new()

-- Add items to batch
batcher:Add("item1", "actions")
batcher:Add("item2", "actions")
batcher:AddFirst("priority_item", "actions") -- Adds to front

-- Process batches
batcher.OnProcess:Connect(function(batch, discriminator)
    print("Processing batch:", #batch, "items")
    for _, item in batch do
        -- Process each item
        print("Processing:", item)
    end
end)
```

### Priority Queue System
```lua
local batcher = Batcher.new()

-- Normal priority actions
batcher:Add("normal_action_1", "gameActions")
batcher:Add("normal_action_2", "gameActions")

-- High priority actions (processed first)
batcher:AddFirst("urgent_action", "gameActions")

-- Handle different action types
batcher.OnProcess:Connect(function(batch, discriminator)
    if discriminator == "gameActions" then
        for _, action in batch do
            handleGameAction(action)
        end
    end
end)
```

### Performance Optimization
```lua
local batcher = Batcher.new()

-- Instead of processing 1000 items individually:
for i = 1, 1000 do
    batcher:Add(data[i], "bulkUpdate")
end

-- Process in batches
batcher.OnProcess:Connect(function(batch, discriminator)
    -- Process entire batch at once for better performance
    processBulkData(batch)
end)
```

## Implementation Details

### Thread Management
- Each discriminator gets its own processing thread
- Threads are automatically created and cleaned up
- Uses `task.defer()` for non-blocking batch processing

### Memory Management
- Batches are automatically cleared after processing
- Processor threads are cleaned up after completion
- No memory leaks from completed batches

### Error Handling
- Batch processing is isolated per discriminator
- Failed batches don't affect other batch types
- Thread-safe operations prevent race conditions

## Best Practices

1. **Use Discriminators**: Always use discriminators to separate different types of operations
2. **Batch Size**: Consider the optimal batch size for your use case
3. **Error Handling**: Implement proper error handling in your OnProcess callbacks
4. **Cleanup**: The library handles cleanup automatically, but ensure your processing logic is robust

## Dependencies

- [`OrderedSignal`](TLib/OrderedSignal/init.luau): Used for event handling
- Standard Roblox APIs: `task.defer()`, `table.insert()`

## Performance Characteristics

- **Time Complexity**: O(1) for adding items, O(n) for processing batches
- **Memory Usage**: Minimal overhead per batch, automatic cleanup
- **Concurrency**: Non-blocking batch processing with thread isolation

## Integration

BatchLib integrates seamlessly with other TLib modules:
- Use with [`DataLib`](TLib/DataLib/init.luau) for batch data operations
- Combine with [`NetLib`](TLib/NetLib/init.luau) for batch network requests
- Pair with [`PromiseLib`](TLib/PromiseLib/init.luau) for async batch processing