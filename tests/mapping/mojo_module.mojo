# ===----------------------------------------------------------------------=== #
# Test for MappingProtocolBuilder.
#
# Exposes a SimpleList type to Python that supports:
#   - len(obj)       via mp_length
#   - obj[i]         via mp_subscript
#   - obj[i] = v     via mp_ass_subscript (assignment)
#   - del obj[i]     via mp_ass_subscript (deletion)
# ===----------------------------------------------------------------------=== #

from std.os import abort
from std.memory import Pointer
from std.utils import Variant
from std.python import PythonObject
from std.python.bindings import PythonModuleBuilder
from std.python.conversions import ConvertibleToPython

from pontoneer import MappingProtocolBuilder


struct SimpleList(Defaultable, Movable, Writable):
    var data: List[Int]

    def __init__(out self):
        self.data = []

    @staticmethod
    def from_list(items: PythonObject) raises -> PythonObject:
        var result = SimpleList()
        for item in items:
            result.data.append(Int(py=item))
        return PythonObject(alloc=result^)

    @staticmethod
    def py__len__(self_ptr: Pointer[Self, MutAnyOrigin]) raises -> Int:
        return len(self_ptr[].data)

    @staticmethod
    def py__getitem__(
        self_ptr: Pointer[Self, MutAnyOrigin], index: PythonObject
    ) raises -> PythonObject:
        var i = Int(py=index)
        if i < 0 or i >= len(self_ptr[].data):
            raise Error("index out of range")
        return PythonObject(self_ptr[].data[i])

    @staticmethod
    def py__setitem__(
        self_ptr: Pointer[Self, MutAnyOrigin],
        index: PythonObject,
        value: Variant[PythonObject, Int],
    ) raises -> None:
        var i = Int(py=index)
        if i < 0 or i >= len(self_ptr[].data):
            raise Error("index out of range")
        if value.isa[PythonObject]():
            self_ptr[].data[i] = Int(py=value[PythonObject])
        else:
            _ = self_ptr[].data.pop(i)

    def write_to(self, mut writer: Some[Writer]):
        writer.write("SimpleList(len=", len(self.data), ")")


# SimpleListV uses value-receiver handlers (def(self: Self, ...) instead of
# def(self_ptr: Pointer[Self, MutAnyOrigin], ...)).
# Read-only handlers use the non-raising overload; mutating ones use raising
# ptr-receiver since they need to modify the Python-owned object in place.
struct SimpleListV(Defaultable, Movable, Writable):
    var data: List[Int]

    def __init__(out self):
        self.data = []

    @staticmethod
    def from_list(items: PythonObject) raises -> PythonObject:
        var result = SimpleListV()
        for item in items:
            result.data.append(Int(py=item))
        return PythonObject(alloc=result^)

    # Non-raising value receiver
    def py__len__(self) -> Int:
        return len(self.data)

    # Raising value receiver
    def py__getitem__(self, index: PythonObject) raises -> PythonObject:
        var i = Int(py=index)
        if i < 0 or i >= len(self.data):
            raise Error("index out of range")
        return PythonObject(self.data[i])

    # Mutation still uses pointer receiver so changes are visible on the Python object
    @staticmethod
    def py__setitem__(
        self_ptr: Pointer[Self, MutAnyOrigin],
        index: PythonObject,
        value: Variant[PythonObject, Int],
    ) raises -> None:
        var i = Int(py=index)
        if i < 0 or i >= len(self_ptr[].data):
            raise Error("index out of range")
        if value.isa[PythonObject]():
            self_ptr[].data[i] = Int(py=value[PythonObject])
        else:
            _ = self_ptr[].data.pop(i)

    def write_to(self, mut writer: Some[Writer]):
        writer.write("SimpleListV(len=", len(self.data), ")")


# A handler result whose conversion to Python fails.
struct Unconvertible(ConvertibleToPython, ImplicitlyCopyable):
    comptime ConversionToPythonErrorType = Error

    def __init__(out self):
        pass

    def to_python_object(var self) raises -> PythonObject:
        raise Error("conversion failed")


struct BadItems(Defaultable, Movable, Writable):
    def __init__(out self):
        pass

    def py__getitem__(self, index: PythonObject) raises -> Unconvertible:
        return Unconvertible()

    def write_to(self, mut writer: Some[Writer]):
        writer.write("BadItems()")


@export
def PyInit_mojo_module() abi("C") -> PythonObject:
    try:
        var b = PythonModuleBuilder("mojo_module")
        ref tb = (
            b.add_type[SimpleList]("SimpleList")
            .def_init_defaultable[SimpleList]()
            .def_staticmethod[SimpleList.from_list]("from_list")
        )
        var mpb = MappingProtocolBuilder[SimpleList](tb)
        _ = (
            mpb.def_len[SimpleList.py__len__]()
            .def_getitem[SimpleList.py__getitem__]()
            .def_setitem[SimpleList.py__setitem__]()
        )
        ref tbv = (
            b.add_type[SimpleListV]("SimpleListV")
            .def_init_defaultable[SimpleListV]()
            .def_staticmethod[SimpleListV.from_list]("from_list")
        )
        var mpbv = MappingProtocolBuilder[SimpleListV](tbv)
        _ = (
            mpbv.def_len[SimpleListV.py__len__]()
            .def_getitem[SimpleListV.py__getitem__]()
            .def_setitem[SimpleListV.py__setitem__]()
        )
        ref tbb = b.add_type[BadItems]("BadItems").def_init_defaultable[
            BadItems
        ]()
        var mpbb = MappingProtocolBuilder[BadItems](tbb)
        _ = mpbb.def_getitem[BadItems.py__getitem__]()
        return b.finalize()
    except e:
        abort(String("failed to create Python module: ", e))
