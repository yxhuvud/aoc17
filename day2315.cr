program = File.read(ARGV[0]).lines

alias Val = Int32

class Machine
  abstract struct Op
    property r1 : Val
    property r2 : Val

    def initialize(r1, r2, machine, line, size)
      if r1.to_i32?
        @r1 = 2 * line + 2
        machine.regs[@r1] = r1.to_i32
      else
        @r1 = r1[0].ord - 'a'.ord
      end
      if self.class.two?
        if r2.to_i32?
          @r2 = 2 * line + 1 + 2
          machine.regs[@r2] = r2.to_i32
        else
          @r2 = r2[0].ord - 'a'.ord
        end
      else
        @r2 = -1
      end
    end
  end

  struct Hlf < Op
    def self.match?(str)
      /hlf (.)/.match(str)
    end

    def self.two?
      false
    end

    def call(machine)
      machine.regs[r1] /= 2
    end
  end

  struct Tpl < Op
    def self.match?(str)
      /tpl (.)/.match(str)
    end

    def self.two?
      false
    end

    def call(machine)
      machine.regs[r1] *= 3
    end
  end

  struct Inc < Op
    def self.match?(str)
      /inc (.)/.match(str)
    end

    def self.two?
      false
    end

    def call(machine)
      machine.regs[r1] += 1
    end
  end

  struct Jmp < Op
    def self.match?(str)
      /jmp ([-+\w]+)/.match(str)
    end

    def self.two?
      false
    end

    def call(machine)
      machine.pos += machine.regs[r1] - 1
    end
  end

  struct Jie < Op
    def self.match?(str)
      /jie (.), ([-+\d]+)/.match(str)
    end

    def self.two?
      true
    end

    def call(machine)
      machine.pos += machine.regs[r2] - 1 if machine.regs[r1].even?
    end
  end

  struct Jio < Op
    def self.match?(str)
      /jio (.), ([-+\d]+)/.match(str)
    end

    def self.two?
      true
    end

    def call(machine)
      machine.pos += machine.regs[r2] - 1 if machine.regs[r1] == 1
    end
  end

  property regs : Array(Int32)
  property pos, invoked
  property program : Array(Op)

  def initialize(program)
    @regs = [0i32] * (program.size*2 + 2)
    @pos = 0
    @invoked = 0
    @program = Array(Op).new
    program.each_with_index do |op, i|
      a = b = "fail"
      t = [Hlf, Tpl, Inc, Jmp, Jie, Jio].find do |klass|
        m = klass.match?(op)

        if m
          if klass.two?
            b = m[2]
          end
          a = m[1]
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
puts "part1: #{prog.regs[1]}"
prog.pos = 0
prog.regs[1] = 0i32
prog.run
puts "part2: #{prog.regs[1]}"
