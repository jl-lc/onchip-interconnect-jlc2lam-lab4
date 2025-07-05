# Patterns to implement
import random

random.seed(10)

class PatternGenerator:
    #x_nodes and y_nodes is x_max + 1, y_max + 1
    def __init__(self, x_nodes, y_nodes, x_w, y_w):
        self.x_nodes = x_nodes
        self.y_nodes = y_nodes

        self.x_w = x_w
        self.y_w = y_w

    # TODO: add all packet generation methods

    def random(self, x, y):

    def local_random(self, x, y, x_sigma, y_sigma):

    def all_to_row(self, x, y, row):

    def all_to_col(self, x, y, col):

    def all_to_one(self, x, y, x_targ, y_targ):

    def bit_rev(self, x, y):

    def tornado(self, x, y):

    def transpose(self, x, y):

