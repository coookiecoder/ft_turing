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
	 docker run ft_turing machine/unary_sub.json "111-11="
