local counts = require "SuQingMFSAmmoBoxCounts"

-- The item mappers exist once the world dictionary has finished loading.
Events.OnGameStart.Add(counts.sync)
