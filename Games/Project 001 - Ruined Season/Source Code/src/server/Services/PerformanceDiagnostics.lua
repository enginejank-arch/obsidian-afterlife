--!strict
-- RUINED_SEASON | PerformanceDiagnostics
-- Disabled-by-default, bounded server performance telemetry.
-- No timing samples or profiler calls are collected while disabled.

local Diagnostics = {
	Enabled = false,
}

local SAMPLE_CAPACITY = 120
local metrics = {}
local counters = {}

local function finite(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

local function getMetric(label: string)
	local metric = metrics[label]
	if metric == nil then
		metric = {
			Count = 0,
			TotalSeconds = 0,
			MaxSeconds = 0,
			LastSeconds = 0,
			Samples = table.create(SAMPLE_CAPACITY),
			SampleCount = 0,
			NextSample = 1,
		}
		metrics[label] = metric
	end
	return metric
end

local function recordDuration(label: string, elapsedSeconds: number)
	local metric = getMetric(label)
	metric.Count += 1
	metric.TotalSeconds += elapsedSeconds
	metric.MaxSeconds = math.max(metric.MaxSeconds, elapsedSeconds)
	metric.LastSeconds = elapsedSeconds
	metric.Samples[metric.NextSample] = elapsedSeconds
	metric.SampleCount = math.min(SAMPLE_CAPACITY, metric.SampleCount + 1)
	metric.NextSample = (metric.NextSample % SAMPLE_CAPACITY) + 1
end

function Diagnostics.Measure(label: string, operation: () -> ...any): ...any
	if not Diagnostics.Enabled then
		return operation()
	end
	assert(typeof(label) == "string" and #label > 0 and #label <= 80, "InvalidMetricLabel")
	assert(typeof(operation) == "function", "InvalidMetricOperation")

	local profileOpen = false
	if typeof(debug) == "table" and typeof(debug.profilebegin) == "function" then
		profileOpen = pcall(debug.profilebegin, "RUINED_SEASON/" .. label)
	end

	local startedAt = os.clock()
	local packed = table.pack(pcall(operation))
	local elapsedSeconds = math.max(0, os.clock() - startedAt)

	if profileOpen and typeof(debug.profileend) == "function" then
		pcall(debug.profileend)
	end
	recordDuration(label, elapsedSeconds)

	if not packed[1] then
		error(packed[2], 2)
	end
	return table.unpack(packed, 2, packed.n)
end

function Diagnostics.ObserveDuration(label: string, elapsedSeconds: number)
	if not Diagnostics.Enabled then return end
	assert(typeof(label) == "string" and #label > 0 and #label <= 80, "InvalidMetricLabel")
	assert(finite(elapsedSeconds), "InvalidDuration")
	recordDuration(label, math.max(0, elapsedSeconds))
end

function Diagnostics.Increment(counterName: string, amount: number?)
	if not Diagnostics.Enabled then return end
	assert(typeof(counterName) == "string" and #counterName > 0 and #counterName <= 80, "InvalidCounterName")
	local increment = if amount == nil then 1 else amount
	assert(finite(increment), "InvalidCounterAmount")
	counters[counterName] = (counters[counterName] or 0) + increment
end

function Diagnostics.GetSnapshot()
	local metricSnapshots = {}
	for label, metric in pairs(metrics) do
		local samples = {}
		for index = 1, SAMPLE_CAPACITY do
			local sample = metric.Samples[index]
			if sample ~= nil then table.insert(samples, sample) end
		end
		table.sort(samples)
		local sampleCount = #samples
		local p50 = if sampleCount > 0 then samples[math.max(1, math.ceil(sampleCount * 0.50))] else 0
		local p95 = if sampleCount > 0 then samples[math.max(1, math.ceil(sampleCount * 0.95))] else 0
		metricSnapshots[label] = {
			Count = metric.Count,
			SampleCount = sampleCount,
			AverageMs = if metric.Count > 0 then metric.TotalSeconds / metric.Count * 1000 else 0,
			P50Ms = p50 * 1000,
			P95Ms = p95 * 1000,
			MaxMs = metric.MaxSeconds * 1000,
			LastMs = metric.LastSeconds * 1000,
		}
	end
	return {
		Enabled = Diagnostics.Enabled,
		CapturedAtUnix = os.time(),
		Metrics = metricSnapshots,
		Counters = table.clone(counters),
	}
end

function Diagnostics.GetDataStoreBudgetSnapshot(dataStoreService: any)
	assert(dataStoreService ~= nil, "DataStoreServiceRequired")
	local result = {
		CapturedAtUnix = os.time(),
		Budgets = {},
	}
	for _, name in ipairs({
		"StandardRead",
		"StandardWrite",
		"StandardList",
		"StandardRemove",
		"OrderedRead",
		"OrderedWrite",
		"OrderedList",
		"OrderedRemove",
	}) do
		local requestType = Enum.DataStoreRequestType[name]
		if requestType ~= nil then
			local ok, budget = pcall(function()
				return dataStoreService:GetRequestBudgetForRequestType(requestType)
			end)
			if ok and finite(budget) then
				result.Budgets[name] = budget
			end
		end
	end
	return result
end

function Diagnostics.Reset()
	table.clear(metrics)
	table.clear(counters)
end

return Diagnostics
