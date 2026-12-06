import tkinter as tk

MARKER = "DRAGAN Alexandru-Catalin | dragan.catalin@365.univ-ovidius.ro | P29"

root = tk.Tk()
root.overrideredirect(True)          # fără bară de titlu
root.attributes("-topmost", True)    # mereu deasupra
root.geometry("+20+20")              # colțul stânga-sus; se mută dacă acoperă ceva
tk.Label(root, text=MARKER, font=("Arial", 16, "bold"),
         fg="white", bg="#B00020", padx=10, pady=4).pack()
root.bind("<Escape>", lambda e: root.destroy())
root.mainloop()
