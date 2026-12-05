local api = require("fossil.api")
local ticket = require("fossil.ui.ticket")

describe("ticket creation", function()
    local tmp, original_cwd, original_home, original_input, original_select, original_notify

    before_each(function()
        tmp = vim.fn.tempname()
        original_cwd, original_home = vim.fn.getcwd(), vim.env.FOSSIL_HOME
        original_input, original_select, original_notify = vim.ui.input, vim.ui.select, vim.notify
        vim.fn.mkdir(tmp .. "/checkout", "p")
        vim.fn.mkdir(tmp .. "/home", "p")
        vim.env.FOSSIL_HOME = tmp .. "/home"
        vim.cmd.cd(tmp .. "/checkout")

        for _, subcommand in ipairs({ "init", "open" }) do
            local output, code = api.exec({ subcommand, tmp .. "/repo.fossil" })
            assert.are.equal(0, code, table.concat(output, "\n"))
        end
    end)

    after_each(function()
        vim.ui.input, vim.ui.select, vim.notify = original_input, original_select, original_notify
        vim.env.FOSSIL_HOME = original_home
        vim.cmd("silent! %bwipeout!")
        vim.cmd.cd(original_cwd)
        vim.fn.delete(tmp, "rf")
    end)

    it("creates and displays the first ticket in an empty checkout", function()
        local title = "First ticket"
        local result
        vim.notify = function(message)
            result = message
        end
        vim.ui.input = function(opts, callback)
            callback(opts.prompt == "Title (required): " and title or "")
        end
        vim.ui.select = function(items, _, callback)
            callback(items[#items])
        end

        ticket.open_ticket_window()
        vim.fn.maparg("c", "n", false, true).callback()

        assert.is_true(vim.wait(7000, function()
            return result ~= nil
        end))
        assert.are.equal("Created ticket.", result)
        assert.is_truthy(table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n"):find(title, 1, true))
    end)
end)
