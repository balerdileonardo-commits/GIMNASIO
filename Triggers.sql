USE Gimnasio;

-- Disminuye el Stock de los productos
DELIMITER //
CREATE TRIGGER tr_after_insert_DetalleVenta
AFTER INSERT ON DetalleVenta
FOR EACH ROW
BEGIN
    UPDATE Producto
    SET Stock = Stock - NEW.Cantidad
    WHERE Idproducto = NEW.Idproducto;
END//
DELIMITER ;

-- Actualiza Stock si hay devolución 
DELIMITER //
CREATE TRIGGER tr_after_update_DetalleVenta
AFTER UPDATE ON DetalleVenta
FOR EACH ROW
BEGIN
    IF OLD.Cantidad != NEW.Cantidad THEN
        UPDATE Producto
        SET Stock = Stock + (OLD.Cantidad - NEW.Cantidad)
        WHERE Idproducto = OLD.Idproducto;
    END IF;
END//
DELIMITER ;

-- Comprueba si la capacidad de la zona asignada para la clase tiene cupo, antes de reservar.
DELIMITER //
CREATE TRIGGER tr_before_insert_ReservaClase
BEFORE INSERT ON ReservaClase
FOR EACH ROW
BEGIN
    DECLARE v_capacidad INT;
    DECLARE v_reservas INT;
    SELECT z.Capacidad
    INTO v_capacidad
    FROM clase AS c
    JOIN zona AS z ON c.Idzona = z.Idzona
    WHERE c.Idclase = NEW.Idclase;
    SELECT COUNT(*)
    INTO v_reservas
    FROM reservaclase
    WHERE Idclase = NEW.Idclase AND Cancelada = 0;
    IF v_reservas >= v_capacidad THEN
        SIGNAL SQLSTATE "45000"
        SET MESSAGE_TEXT = "La clase ha alcanzado su capacidad máxima de reservas.";
    END IF;
END//
DELIMITER ;