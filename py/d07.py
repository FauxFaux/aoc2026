import time

T = """
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
"""

with open('../sql/d07.csv') as f:
    T = f.read()

from ortools.linear_solver import pywraplp
solver = pywraplp.Solver.CreateSolver("GLOP")
if not solver:
    raise Exception("Solver not found")

def coord(s):
    return int(s.split(',')[0]), int(s.split(',')[1])

added = dict()
def var_pair(s):
    if s not in added:
        x = solver.NumVar(0, 30000, s + 'x')
        y = solver.NumVar(0, 30000, s + 'y')
        added[s] = (x, y)
        return x, y
    return added[s]

def main():
    for line in T.strip().split('\n'):
        pts = line.split(' ')
        if pts[2] == 'at':
            x, y = var_pair(pts[0])
            ix, iy = coord(pts[3])
            solver.Add(x == ix)
            solver.Add(y == iy)
        elif pts[3] == 'from':
            lx, ly = var_pair(pts[0])
            rx, ry = var_pair(pts[4])
            ix, iy = coord(pts[2])
            solver.Add(lx == rx + ix)
            solver.Add(ly == ry + iy)
            # print(pts[0], pts[4], pts[2])
        elif pts[4] == 'and':
            ax, ay = var_pair(pts[0])
            bx, by = var_pair(pts[3])
            cx, cy = var_pair(pts[5])
            # print(pts[0], pts[3], pts[5])
            # a is between b and c
            solver.Add(2 * ax == bx + cx)
            solver.Add(2 * ay == by + cy)
    # print(model)
    # solver = cp_model.CpSolver()
    # status = solver.solve(model)
    import time
    start = time.time()
    status = solver.Solve()
    end = time.time()
    print(end - start)
    print(status, pywraplp.Solver.OPTIMAL)
    sx, sy = var_pair('X')
    print(sx.solution_value(), sy.solution_value())

if __name__ == '__main__':
    main()
