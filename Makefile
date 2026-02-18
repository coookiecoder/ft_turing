TARGET = ft_turing

SOURCES = loader.ml machine.ml main.ml

OBJS = $(SOURCES:.ml=.cmx)
BYTE_OBJS = $(SOURCES:.ml=.cmo)

OCAMLOPT = ocamlfind ocamlopt
OCAMLC = ocamlfind ocamlc

PACKAGES = yojson
PACKAGES_DEPS = ocamlfind.1.9.8 yojson.3.0.0
FLAGS = -package $(PACKAGES) -linkpkg -g

all: deps $(TARGET)

$(TARGET): $(OBJS)
	$(OCAMLOPT) $(FLAGS) -o $(TARGET) $(OBJS)

byte: deps $(BYTE_OBJS)
	$(OCAMLC) $(FLAGS) -o $(TARGET).byte $(BYTE_OBJS)

%.cmx: %.ml
	$(OCAMLOPT) $(FLAGS) -c $<

%.cmo: %.ml
	$(OCAMLC) $(FLAGS) -c $<

deps:
	@for pkg in $(PACKAGES_DEPS); do opam install -y $$pkg; done;

clean:
	rm -f *.cmx *.cmi *.cmo *.o

fclean: clean
	rm -f $(TARGET) $(TARGET).byte

re: fclean all

depend:
	ocamldep $(SOURCES) > .depend

-include .depend

docker_build:
	docker build -t ft_turing .

docker_run:
	docker run ft_turing machine/unary_sub.json "1111-11="
	docker run ft_turing machine/unary_add.json "1111+11="
	docker run ft_turing machine/palindrome.json "1000000001"
	docker run ft_turing machine/palindrome.json "10000000011"
	docker run ft_turing machine/0n1n.json "000111"
	docker run ft_turing machine/0n1n.json "0001111"
	docker run ft_turing machine/02n.json "00"
	docker run ft_turing machine/02n.json "000"

docker_run_utm:
	docker run ft_turing machine/universal_turing_machine.json "1.+=|.|ABCDE|A|E|A.A.RA1A1RA+A+RA=B.LB1C=LB+E.LC1C1LC+D1RD1D1RD=E.R|_11+1111="

