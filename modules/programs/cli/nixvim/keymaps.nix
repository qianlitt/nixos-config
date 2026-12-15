{
  flake.modules.homeManager."nixvim.base" = let
    bind = mode: key: action: desc: {
      inherit mode key action;
      options = {
        inherit desc;
        silent = true;
      };
    };
    normal = bind "n";
    motion = mode: key: action: desc: {
      inherit mode key action;
      options = {
        inherit desc;
        expr = true;
        silent = true;
      };
    };
  in {
    programs.nixvim.keymaps = [
      # 无计数时按屏幕行移动，有计数时按实际行移动。
      (motion ["n" "x"] "j" "v:count ? 'j' : 'gj'" "Down")
      (motion ["n" "x"] "<Down>" "v:count ? 'j' : 'gj'" "Down")
      (motion ["n" "x"] "k" "v:count ? 'k' : 'gk'" "Up")
      (motion ["n" "x"] "<Up>" "v:count ? 'k' : 'gk'" "Up")
      (motion "n" "n" "v:searchforward ? 'nzv' : 'Nzv'" "Next Search Result")
      (motion "n" "N" "v:searchforward ? 'Nzv' : 'nzv'" "Previous Search Result")
      (motion ["x" "o"] "n" "v:searchforward ? 'n' : 'N'" "Next Search Result")
      (motion ["x" "o"] "N" "v:searchforward ? 'N' : 'n'" "Previous Search Result")
      (normal "<Esc>" "<cmd>nohlsearch<cr><Esc>" "Clear Search Highlight")
      (normal "<leader>ur" "<cmd>nohlsearch<bar>diffupdate<bar>redraw!<cr>" "Refresh Screen and Diff")

      # 编辑
      (bind ["n" "i" "x" "s"] "<C-s>" "<cmd>write<cr><Esc>" "Save File")
      (normal "<A-j>" "<cmd>execute 'move .+' . v:count1<cr>==" "Move Line Down")
      (normal "<A-k>" "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==" "Move Line Up")
      (bind "i" "<A-j>" "<Esc><cmd>move .+1<cr>==gi" "Move Line Down")
      (bind "i" "<A-k>" "<Esc><cmd>move .-2<cr>==gi" "Move Line Up")
      (bind "x" "<A-j>" ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv" "Move Selection Down")
      (bind "x" "<A-k>" ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv" "Move Selection Up")
      (bind "x" "<" "<gv" "Indent Left")
      (bind "x" ">" ">gv" "Indent Right")
      (normal "<leader>fn" "<cmd>enew<cr>" "New File")
      (normal "<leader>bb" "<C-^>" "Switch to Alternate Buffer")
      (normal "<leader>`" "<C-^>" "Switch to Alternate Buffer")
      (normal "<leader>qq" "<cmd>qa<cr>" "Quit All")

      # 窗口与标签页
      (normal "<C-h>" "<C-w>h" "Go to Left Window")
      (normal "<C-j>" "<C-w>j" "Go to Lower Window")
      (normal "<C-k>" "<C-w>k" "Go to Upper Window")
      (normal "<C-l>" "<C-w>l" "Go to Right Window")
      (normal "<C-Up>" "<cmd>resize +2<cr>" "Increase Window Height")
      (normal "<C-Down>" "<cmd>resize -2<cr>" "Decrease Window Height")
      (normal "<C-Left>" "<cmd>vertical resize -2<cr>" "Decrease Window Width")
      (normal "<C-Right>" "<cmd>vertical resize +2<cr>" "Increase Window Width")
      (normal "<leader>-" "<C-w>s" "Split Window Below")
      (normal "<leader>|" "<C-w>v" "Split Window Right")
      (normal "<leader>wd" "<C-w>c" "Close Window")
      (normal "<leader><tab><tab>" "<cmd>tabnew<cr>" "New Tab")
      (normal "<leader><tab>d" "<cmd>tabclose<cr>" "Close Tab")
      (normal "<leader><tab>o" "<cmd>tabonly<cr>" "Close Other Tabs")
      (normal "<leader><tab>f" "<cmd>tabfirst<cr>" "First Tab")
      (normal "<leader><tab>l" "<cmd>tablast<cr>" "Last Tab")
      (normal "<leader><tab>[" "<cmd>tabprevious<cr>" "Previous Tab")
      (normal "<leader><tab>]" "<cmd>tabnext<cr>" "Next Tab")

      # 列表与语法检查
      (normal "<leader>xq" {
        __raw = ''
          function()
            if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
              vim.cmd.cclose()
            else
              vim.cmd.copen()
            end
          end
        '';
      } "Toggle Quickfix List")
      (normal "<leader>xl" {
        __raw = ''
          function()
            local list = vim.fn.getloclist(0, { id = 0, winid = 0 })
            if list.id == 0 then
              vim.notify("No location list")
            elseif list.winid ~= 0 then
              vim.cmd.lclose()
            else
              vim.cmd.lopen()
            end
          end
        '';
      } "Toggle Location List")
      (normal "<leader>ui" "<cmd>Inspect<cr>" "Inspect Position")
      (normal "<leader>uI" "<cmd>InspectTree<cr>" "Inspect Syntax Tree")
    ];
  };
}
