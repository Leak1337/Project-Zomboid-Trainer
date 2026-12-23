-- Kahlua's first-pivot table.sort can overflow on ordered catalogs.
-- Merge adjacent runs iteratively and reuse one buffer for every pass.
local function ascending(a,b) return a < b end

function PZTSort(rows,less)
    less = less or ascending
    local n, width = #rows, 1
    local src, dst = rows, {}
    while width < n do
        for first=1,n,width*2 do
            local mid = math.min(first+width,n+1)
            local last = math.min(first+2*width-1,n)
            local left,right = first,mid
            for i=first,last do
                if right <= last and (left >= mid or less(src[right],src[left])) then
                    dst[i] = src[right]
                    right = right+1
                else
                    dst[i] = src[left]
                    left = left+1
                end
            end
        end
        src,dst = dst,src
        width = width*2
    end
    if src ~= rows then
        for i=1,n do rows[i] = src[i] end
    end
end
