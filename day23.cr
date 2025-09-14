program = File.read(ARGV[0]).lines

alias Val = Int32

class Machine
  abstract struct Op
    property r1 : Val
    property r2 : Val

    def initialize(r1, r2, machine, line, size)
      if r1.to_i64?
        @r1 = 2 * line + 8
        machine.regs[@r1] = r1.to_i64
      else
        @r1 = r1[0].ord - 'a'.ord
      end
      if r2.to_i64?
        @r2 = 2 * line + 1 + 8
        machine.regs[@r2] = r2.to_i64
      else
        @r2 = r2[0].ord - 'a'.ord
      end
    end
  end

  struct Set < Op
    def self.match?(str)
      /set (.) ([-\w]+)/.match(str)
    end

    def call(machine)
      machine.regs[r1] = machine.regs[r2]
    end
  end

  struct Add < Op
    def self.match?(str)
      /add (.) ([-\w]+)/.match(str)
    end

    def call(machine)
      machine.regs[r1] += machine.regs[r2]
    end
  end

  struct Sub < Op
    def self.match?(str)
      /sub (.) ([-\w]+)/.match(str)
    end

    def call(machine)
      machine.regs[r1] -= machine.regs[r2]
    end
  end

  struct Mul < Op
    def self.match?(str)
      /mul (.) ([-\w]+)/.match( str)
    end

    def call(machine)
      machine.invoked += 1
      machine.regs[r1] *= machine.regs[r2]
    end
  end

  struct Mod < Op
    def self.match?(str)
      /mod (.) ([-\w]+)/.match(str)
    end

    def call(machine)
      machine.regs[r1] %= machine.regs[r2]
    end
  end

  struct Jgz < Op
    def self.match?(str)
      /jgz (.) ([-\w]+)/.match(str)
    end

    def call(machine)
      machine.pos += machine.regs[r2] - 1 if machine.regs[r1] > 0
    end
  end

  struct Jnz < Op
    def self.match?(str)
      /jnz (.) ([-\w]+)/.match( str)
    end

    def call(machine)
      machine.pos += machine.regs[r2] - 1 if machine.regs[r1] != 0
    end
  end

  property regs : Array(Int64)
  property pos, invoked
  property program : Array(Op)

  def initialize(program)
    @regs = [0i64] * (program.size*2 + 8)
    @pos = 0
    @invoked = 0
    @program = Array(Op).new
    program.each_with_index do |op, i|
      a = b = "fail"
      t = [Set, Add, Sub, Mul, Mod, Jgz, Jnz].find do |klass|
        m = klass.match?(op)
        if m
          a = m[1]
          b = m[2]
        end
      end || raise "Unhandled: #{op}"
      @program << t.new(a, b, self, i, program.size)
    end
  end

  def run
    until pos == program.size
      program[pos].call(self)
      @pos += 1
    end
  end
end

prog = Machine.new(program)
prog.run
puts "part1: #{prog.invoked}"

replacement = <<-EOS
set g b
mul g 1
mul g 1
mod g d
jgz g 3
set f 0
jnz 1 7
add d 1
set g d
mul g g
sub g b
jgz g 2
jgz 1 -13
EOS

program[11..23] = replacement.lines
prog = Machine.new(program)
prog.regs[0] = 1_i64
prog.run
puts "part2: #{prog.regs[7]}"
