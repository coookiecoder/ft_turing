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

docker:
	docker build -t ft_turing .
	docker run ft_turing machine/unary_sub.json "1111-11="
	docker run ft_turing machine/unary_add.json "1111+11="
	docker run ft_turing machine/palindrome_decider.json "0110"
	docker run ft_turing machine/palindrome_decider.json "0111"
	docker run ft_turing machine/zero_n_one_n.json "000111"
	docker run ft_turing machine/zero_n_one_n.json "0001111"
	docker run ft_turing machine/even_zeros.json.json "00"
	docker run ft_turing machine/even_zeros.json.json "000"
	docker run ft_turing machine/universal_turing_machine.json "A;^11+1.;(A,1,A,1,R)|(A,+,B,1,R)|(B,1,B,1,R)|(B,.,C,.,L)|(C,1,H,.,L)"

